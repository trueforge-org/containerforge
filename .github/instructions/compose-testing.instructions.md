---
description: "healthchecks.yaml and ci/*.yaml rules: follow the JSON schemas of forgetool, prefer real port/HTTP/file assertions, never weaken tests to make them pass."
applyTo: "apps/*/healthchecks.yaml,apps/*/docker-compose.yaml,apps/*/ci/*.yaml"
paths:
  - "apps/*/healthchecks.yaml"
  - "apps/*/docker-compose.yaml"
  - "apps/*/ci/*.yaml"
---

# Container test rules (healthchecks.yaml, docker-compose.yaml, ci/*.yaml)

> **Transitional:** the legacy files (`settings.yaml`, `container-test.yaml`) still exist next to the compose files and are still used by the older pinned forgetool. Edit BOTH sets for anything that exists in both, and never delete the legacy files yet. They are removed in a later cleanup, once the pinned forgetool supports `--dir` and all apps are verified. The legacy rules are in `container-test.instructions.md` and `settings-yaml.instructions.md`. While both exist, the probes (`http`, `tcp`, `healthCommands`, `filePaths`) in `container-test.yaml` and `healthchecks.yaml` MUST be identical.

Container tests are compose scenarios. `docker-compose.yaml` is the base, every file in `ci/` is an overlay, and `healthchecks.yaml` holds the probes. How to write the compose file itself is in [docker-compose.instructions.md](docker-compose.instructions.md).

## Schema

- `healthchecks.yaml` MUST follow `healthchecks.schema.json` of `forgetool`. Keep the `# yaml-language-server: $schema=...` header used by sibling apps so editors validate live.
- `docker-compose.yaml` and `ci/*.yaml` MUST keep the `compose-forgetool.schema.json` header used by sibling apps. Everything outside `x-forgetool` is plain compose.

## Scenarios

- Each file in `ci/` is one scenario: `docker-compose.yaml` + that file, run as its own compose project. With no `ci/` files, the base alone is the one scenario. The bare base does NOT run next to the ci files, so a ci file that must also prove the default start needs to say so (for example an empty-bodied overlay with only `x-forgetool.test.mode: service`).
- Overlays use normal compose merge semantics. `x-forgetool` is deep-merged separately: maps merge, lists and scalars replace.
- Name a ci file after what it proves (`version.yaml`, `readonly.yaml`, `with-valkey.yaml`), not after a number.
- Replacements for the legacy runners (keep the legacy `runners` in `container-test.yaml` and the overlays in `ci/` in sync):
  - A one-off command (`<app> --version`, `test -f /some/file`) is an overlay with `entrypoint:` / `command:` and `x-forgetool.test.mode: oneshot`, plus `expectedOutput` and `exitCode` when they matter.
  - A customised main run (extra env, a different command) is an overlay in `service` mode (the default).
  - An app with only one-off scenarios has no service scenario. Do not add a `service` overlay for an app that cannot serve without something CI lacks.
  - A read-only root filesystem is `read_only: true` (plus `tmpfs: [/tmp]` where needed) in an overlay.
- The image under test replaces the app service's image automatically, and also any other service built from the same containerforge repo. Do not hard-code the image under test in an overlay. Other dependencies run from their published images.

## How the checks run

- The image's `HEALTHCHECK` runs `/healthcheck.sh` (from `include/healthcheck.sh`, to be replaced by the `forge-healthcheck` Go binary). The `ubuntu` base image already ships the binary at `/forge-healthcheck` (pinned forgetool release, matching the build architecture), so images built on it inherit it. It reads `/healthchecks.yaml`, which `include/.dockerignore` lets into the build context (next to the legacy `container-test.yaml`, which it also allows) and the app's Dockerfile copies in.
- Every `tcp` and `http` entry is probed from inside the container on `127.0.0.1`. Docker reports the container healthy only when all of them pass, so a wrong port or path here makes the health wait time out even when the app is up. `healthCommands` are probed the same way.
- An `http` entry without `statusCode` accepts any 2xx or 3xx. Set `statusCode` only when the app must answer exactly that code.
- `filePaths` are NOT part of the container `HEALTHCHECK`. They are start-up waits in tests only.
- `HEALTHCHECK_PORT_<port>=<actual>` overrides a probed port when a user changes the listening port.
- With no probes at all, the `HEALTHCHECK` only checks that the main process is alive.
- Health starts after the 120s start period. A wait that times out before then can be a timing problem, not a failing probe.
- When a health wait fails, compare each probe with the port and path the app really serves in its logs, before changing the Dockerfile or the base image.
- `docker compose` services built from containerforge images need no `healthcheck:` of their own, because the image declares one. A third-party dependency image MUST declare its own, so that `depends_on: condition: service_healthy` works.

## Real assertions

- Tests MUST exercise actual runtime behavior: open TCP ports published in `docker-compose.yaml`, HTTP probes where applicable, file/process existence.
- Do NOT weaken or remove assertions to make a failing build pass. Fix the real defect (Dockerfile, start.sh, defaults, compose wiring) instead.
- Do NOT add a fake test, such as a `healthCommand` that always exits 0 or a scenario that skips what it claims to prove.

## Tests that cannot reasonably run

Bypassing a test is allowed when it cannot reasonably run in CI. This is not weakening a test. Examples: a huge game download at first start, a dependency that is not a containerforge app (GPU, broker without an image), Kubernetes, or an API key, token or account. Follow [build-test-protocol.instructions.md](build-test-protocol.instructions.md#tests-that-cannot-reasonably-run-in-ci):

- **A dependency that exists as a containerforge app (postgresql, mariadb, valkey, ...) is wired in compose, not skipped.** Add it as a service with `depends_on: condition: service_healthy`, so the stack starts and the probes can run.
- **Prefer a weak test over skipping the tests completely.** When the app still starts, keep the probes that work without the missing thing: `filePaths` for the binary, `start.sh` and the installer (for example `steamcmd.sh`), a oneshot overlay such as `<app> --version`, and `tcp`/`http` probes for ports that do open. Drop only the `tcp` and `http` probes for ports that never open without it.
- Only when the app cannot start at all, set `x-forgetool.skip: "<reason>"` in `docker-compose.yaml` (see `docker-compose.instructions.md`) so CI skips the scenarios, and keep the real assertions in `healthchecks.yaml`. A ci file can set `skip: ""` to run one scenario anyway.

## What the test can't see

- The base stack runs with only the environment `docker-compose.yaml` and the overlay give it. An image MUST still start without extra environment, so code that only runs when a password is set is not tested at all. Add such files to `filePaths`, and run that path yourself per the build, run and test protocol.
- A port that only opens with an external key or token (for example a tunnel token) MUST NOT get a `tcp` or `http` probe. Check the app's files in `filePaths` instead, and remove the port from `docker-compose.yaml`.
- `tcp` and `http` checks run against the container itself, so they pass when a server only listens on localhost. They do not prove that another container can connect. A dependency wired through `depends_on` and environment does.

## Timeouts

- Keep `x-forgetool.test.timeoutSeconds` equal to `timeoutSeconds` in `container-test.yaml` while both exist. Use a value reasonable for the app's startup (look at sibling apps of the same family). A stack with dependencies needs more than a single container.

## Coverage minimum

- Every port published in `docker-compose.yaml` SHOULD have a corresponding `tcp` (or higher-level) probe in `healthchecks.yaml`.
