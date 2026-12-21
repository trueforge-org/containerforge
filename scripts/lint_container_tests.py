#!/usr/bin/env python3
"""Validate and lint the container tests of every apps/<app>/ (legacy and compose based, side by side).

Two systems are supported until the legacy one is dropped:
  legacy: settings.yaml + container-test.yaml
  new:    docker-compose.yaml + healthchecks.yaml + optional ci/*.yaml

Errors (always fail):
  - container-test.yaml does not match .github/schemas/container-test.schema.json
  - healthchecks.yaml does not match .github/schemas/healthchecks.schema.json
  - an app has no complete set of at least one system; docker-compose.yaml without healthchecks.yaml
    (or vice versa), settings.yaml without container-test.yaml (or vice versa), or ci/ without
    docker-compose.yaml
  - drift: an app with both container-test.yaml and healthchecks.yaml whose probe sections
    (http, tcp, healthCommands, filePaths) differ in parsed content
  - x-forgetool uses an unknown key, an invalid test.mode, or expectedOutput/exitCode without mode oneshot
  - `docker compose -f base [-f ci/X.yaml] config -q` fails for the base or any base + overlay combination
  - include/.dockerignore allow-lists docker-compose.yaml or ci (they must stay out of images) or
    does not allow-list healthchecks.yaml

Ratcheted findings (only a *new* one fails; the existing ones are listed in
.github/lint/container-tests-baseline.json, refresh with `--update-baseline`):
  port-no-probe:<app>:<port>   settings.yaml ports or docker-compose.yaml publish a tcp port that no
                               http/tcp probe covers
  trivial-only:<app>           no http/tcp/healthCommands probe and no runner (legacy) / oneshot
                               scenario (new) with expectedOutput

container-test.schema.json is a copy of
https://github.com/trueforge-org/forgetool/blob/main/pkg/containers/test/container-test.schema.json.
The other schemas in .github/schemas are copies of
https://github.com/trueforge-org/forgetool/tree/main/schemas (compose-forgetool.schema.json is for
editors; its x-forgetool part is checked here by hand). Requires: PyYAML and jsonschema, and the
docker compose plugin unless --skip-compose is given.
"""
import argparse
import concurrent.futures
import glob
import json
import os
import shutil
import subprocess
import sys

import jsonschema
import yaml

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SCHEMA_DIR = os.path.join(ROOT, ".github", "schemas")
SCHEMA = os.path.join(SCHEMA_DIR, "healthchecks.schema.json")
LEGACY_SCHEMA = os.path.join(SCHEMA_DIR, "container-test.schema.json")
BASELINE = os.path.join(ROOT, ".github", "lint", "container-tests-baseline.json")
DOCKERIGNORE = os.path.join(ROOT, "include", ".dockerignore")

FORGETOOL_KEYS = {"service", "skip", "upstream-env-url", "test"}
TEST_KEYS = {"mode", "timeoutSeconds", "expectedOutput", "exitCode"}
PROBE_SECTIONS = ("http", "tcp", "healthCommands", "filePaths")


def load_yaml(path):
    with open(path, encoding="utf-8") as handle:
        return yaml.safe_load(handle) or {}


def check_forgetool(rel, doc):
    """Return errors for the x-forgetool block of one compose file."""
    block = doc.get("x-forgetool")
    if block is None:
        return []
    if not isinstance(block, dict):
        return [f"{rel}: x-forgetool must be a mapping"]
    errors = []
    for key in sorted(set(block) - FORGETOOL_KEYS):
        errors.append(f"{rel}: x-forgetool.{key} is not a known key")
    test = block.get("test")
    if test is None:
        return errors
    if not isinstance(test, dict):
        return errors + [f"{rel}: x-forgetool.test must be a mapping"]
    for key in sorted(set(test) - TEST_KEYS):
        errors.append(f"{rel}: x-forgetool.test.{key} is not a known key")
    mode = test.get("mode")
    if mode is not None and mode not in ("service", "oneshot"):
        errors.append(f"{rel}: x-forgetool.test.mode must be service or oneshot, got {mode!r}")
    if mode != "oneshot":
        for key in ("expectedOutput", "exitCode"):
            if key in test:
                errors.append(f"{rel}: x-forgetool.test.{key} is only valid with mode oneshot")
    return errors


def tcp_ports(doc, service):
    """Container-side tcp ports published by the app service of a compose file."""
    ports = set()
    for entry in ((doc.get("services") or {}).get(service) or {}).get("ports") or []:
        if isinstance(entry, dict):
            if str(entry.get("protocol", "tcp")).lower() == "tcp" and entry.get("target") is not None:
                ports.add(str(entry["target"]))
        else:
            spec = str(entry)
            proto = "tcp"
            if "/" in spec:
                spec, proto = spec.rsplit("/", 1)
            if proto.lower() == "tcp":
                ports.add(spec.split(":")[-1])
    return ports


def check_dockerignore():
    errors = []
    if not os.path.exists(DOCKERIGNORE):
        return [f"{os.path.relpath(DOCKERIGNORE, ROOT)}: missing"]
    with open(DOCKERIGNORE, encoding="utf-8") as handle:
        lines = [line.strip() for line in handle if line.strip() and not line.startswith("#")]
    allowed = {line[1:].strip("/") for line in lines if line.startswith("!")}
    for name in ("docker-compose.yaml", "ci"):
        if name in allowed:
            errors.append(f"include/.dockerignore: {name} must not be allow-listed, it has to stay out of images")
    for name in ("healthchecks.yaml", "container-test.yaml"):
        if name not in allowed:
            errors.append(f"include/.dockerignore: {name} must be allow-listed")
    return errors


def compose_config(base, overlay):
    cmd = ["docker", "compose", "-f", base] + (["-f", overlay] if overlay else []) + ["config", "-q"]
    result = subprocess.run(cmd, capture_output=True, text=True, check=False, cwd=os.path.dirname(base))
    if result.returncode != 0:
        label = os.path.relpath(overlay or base, ROOT)
        return f"{label}: docker compose config failed: {result.stderr.strip()[:200]}"
    return None


def schema_errors(validator, rel, doc):
    out = []
    for error in validator.iter_errors(doc):
        where = "/".join(str(part) for part in error.absolute_path) or "<root>"
        out.append(f"{rel}: {where}: {error.message[:160]}")
    return out


def legacy_findings(app, test, settings):
    keys = set()
    probes = (test.get("http") or []) + (test.get("tcp") or [])
    probed_ports = {str(probe.get("port")) for probe in probes}
    has_probe = bool(probes or test.get("healthCommands"))
    for port in settings.get("ports") or []:
        if str(port.get("protocol", "tcp")).lower() == "tcp" and str(port.get("port")) not in probed_ports:
            keys.add(f"port-no-probe:{app}:{port.get('port')}")
    if not has_probe and not any(r.get("expectedOutput") for r in test.get("runners") or []):
        keys.add(f"trivial-only:{app}")
    return keys


def collect(skip_compose):
    """Return (errors, set of finding keys)."""
    with open(SCHEMA, encoding="utf-8") as handle:
        validator = jsonschema.Draft202012Validator(json.load(handle))
    with open(LEGACY_SCHEMA, encoding="utf-8") as handle:
        legacy_validator = jsonschema.Draft202012Validator(json.load(handle))

    errors = check_dockerignore()
    keys = set()
    compose_jobs = []
    for app_dir in sorted(glob.glob(os.path.join(ROOT, "apps", "*", ""))):
        app = os.path.basename(os.path.dirname(app_dir))
        rel_dir = os.path.relpath(app_dir, ROOT)
        paths = {
            name: os.path.join(app_dir, name)
            for name in ("docker-compose.yaml", "healthchecks.yaml", "settings.yaml", "container-test.yaml")
        }
        has = {name: os.path.exists(path) for name, path in paths.items()}
        has_ci = os.path.isdir(os.path.join(app_dir, "ci"))

        # transitional completeness rules: a complete set of at least one system
        if has["docker-compose.yaml"] != has["healthchecks.yaml"]:
            missing = "healthchecks.yaml" if has["docker-compose.yaml"] else "docker-compose.yaml"
            errors.append(f"{rel_dir}/{missing}: missing, docker-compose.yaml and healthchecks.yaml go together")
        if has["settings.yaml"] != has["container-test.yaml"]:
            missing = "container-test.yaml" if has["settings.yaml"] else "settings.yaml"
            errors.append(f"{rel_dir}/{missing}: missing, settings.yaml and container-test.yaml go together")
        if has_ci and not has["docker-compose.yaml"]:
            errors.append(f"{rel_dir}/ci: ci/ requires docker-compose.yaml")
        new_set = has["docker-compose.yaml"] and has["healthchecks.yaml"]
        legacy_set = has["settings.yaml"] and has["container-test.yaml"]
        if not new_set and not legacy_set:
            errors.append(f"{rel_dir}: no complete test set (docker-compose.yaml + healthchecks.yaml, or settings.yaml + container-test.yaml)")

        legacy = checks = None
        if has["container-test.yaml"]:
            legacy = load_yaml(paths["container-test.yaml"])
            errors.extend(schema_errors(legacy_validator, os.path.relpath(paths["container-test.yaml"], ROOT), legacy))
            if legacy_set:
                keys |= legacy_findings(app, legacy, load_yaml(paths["settings.yaml"]))
        if has["healthchecks.yaml"]:
            checks = load_yaml(paths["healthchecks.yaml"])
            errors.extend(schema_errors(validator, os.path.relpath(paths["healthchecks.yaml"], ROOT), checks))

        if legacy is not None and checks is not None:
            drift = [s for s in PROBE_SECTIONS if (legacy.get(s) or None) != (checks.get(s) or None)]
            if drift:
                errors.append(
                    f"{rel_dir}: container-test.yaml and healthchecks.yaml differ in {', '.join(drift)}"
                )

        if not new_set:
            continue
        base_path = paths["docker-compose.yaml"]
        base = load_yaml(base_path)
        overlays = sorted(glob.glob(os.path.join(app_dir, "ci", "*.yaml")))
        errors.extend(check_forgetool(os.path.relpath(base_path, ROOT), base))
        compose_jobs.append((base_path, None))
        docs = []
        for overlay in overlays:
            doc = load_yaml(overlay)
            docs.append(doc)
            errors.extend(check_forgetool(os.path.relpath(overlay, ROOT), doc))
            compose_jobs.append((base_path, overlay))

        service = (base.get("x-forgetool") or {}).get("service") or app
        probes = (checks.get("http") or []) + (checks.get("tcp") or [])
        probed_ports = {str(probe.get("port")) for probe in probes}
        has_probe = bool(probes or checks.get("healthCommands"))

        for port in sorted(tcp_ports(base, service)):
            if port not in probed_ports:
                keys.add(f"port-no-probe:{app}:{port}")

        oneshot_output = any(
            ((d.get("x-forgetool") or {}).get("test") or {}).get("expectedOutput")
            and ((d.get("x-forgetool") or {}).get("test") or {}).get("mode") == "oneshot"
            for d in [base] + docs
        )
        if not has_probe and not oneshot_output:
            keys.add(f"trivial-only:{app}")

    if skip_compose:
        pass
    elif shutil.which("docker") is None:
        errors.append("docker is not installed, cannot run docker compose config (use --skip-compose to skip)")
    else:
        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
            errors.extend(r for r in pool.map(lambda job: compose_config(*job), compose_jobs) if r)

    return errors, keys


def set_root(root):
    global ROOT, SCHEMA_DIR, SCHEMA, LEGACY_SCHEMA, BASELINE, DOCKERIGNORE
    ROOT = os.path.abspath(root)
    SCHEMA_DIR = os.path.join(ROOT, ".github", "schemas")
    SCHEMA = os.path.join(SCHEMA_DIR, "healthchecks.schema.json")
    LEGACY_SCHEMA = os.path.join(SCHEMA_DIR, "container-test.schema.json")
    BASELINE = os.path.join(ROOT, ".github", "lint", "container-tests-baseline.json")
    DOCKERIGNORE = os.path.join(ROOT, "include", ".dockerignore")


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--root", default=ROOT, help="repository root to lint (default: this repository)")
    parser.add_argument("--update-baseline", action="store_true", help="rewrite the baseline with the current findings")
    parser.add_argument("--skip-compose", action="store_true", help="do not run docker compose config")
    args = parser.parse_args()
    set_root(args.root)

    errors, keys = collect(args.skip_compose)

    if args.update_baseline:
        with open(BASELINE, "w", encoding="utf-8") as handle:
            json.dump(sorted(keys), handle, indent=2)
            handle.write("\n")
        print(f"baseline written: {len(keys)} findings")
        return 1 if errors else 0

    with open(BASELINE, encoding="utf-8") as handle:
        baseline = set(json.load(handle))
    new = sorted(keys - baseline)
    stale = sorted(baseline - keys)

    for message in errors:
        print(f"::error::{message}")
    for key in new:
        print(f"::error::new container test finding not in the baseline: {key}")
    for key in stale:
        print(f"::notice::baseline entry no longer applies, run scripts/lint_container_tests.py --update-baseline: {key}")

    summary = (
        f"container test lint: {len(errors)} errors, {len(new)} new findings, "
        f"{len(keys & baseline)} baselined findings, {len(stale)} stale baseline entries"
    )
    print(summary)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as handle:
            handle.write(f"### {summary}\n")
    return 1 if errors or new else 0


if __name__ == "__main__":
    sys.exit(main())
