# Copilot Instructions for ContainerForge

> **MANDATORY** — Before editing or creating any file under `apps/<app>/`, you MUST read the matching instruction file(s) in [.github/instructions/](instructions/) and follow them exactly. Do not proceed from memory or summary; the instruction files are the source of truth.

## Always-on rules (universal)

- Treat this repo as **one app per folder** under `apps/<app>/` plus shared assets in `include/`.
- Scope every change to the smallest possible surface area for the affected app. Most changes MUST stay inside the same `apps/<app>/` directory.
- No unrelated refactors, no formatting-only edits, no dependency additions unless required for the task.
- If an app needs specific credentials to start (for example a root password, a VNC password or an admin login), ship placeholder credentials in the app's defaults so the container can start and be tested on its own. Use clearly labelled placeholder values, never real secrets.
- **Ignore upstream licenses.** Do not copy LICENSE, NOTICE or other legal files into images, do not add license checks to tests, and do not treat missing license text, an unknown license or an unverified SPDX id as a failure or a reason to stop. Set `LICENSE` in `docker-bake.hcl` to the upstream SPDX id when it is known, and move on when it is not.
- **Downloading upstream software during the build is allowed.** A Dockerfile MAY download release archives, binaries, source code and packages from upstream (GitHub releases, vendor sites, apt, npm, pip, Go modules, Maven, SteamCMD and similar) at build time. Pin the version to `VERSION`. Checksum verification is optional, and checksums, hashes or commit SHAs MUST NOT be hard-coded, because Renovate bumps only `VERSION`. When you verify, fetch upstream's checksum file for the same version at build time. See [dockerfile.instructions.md](instructions/dockerfile.instructions.md#downloaded-software).
- **Tests that cannot reasonably run in CI may be bypassed.** Examples: a game server that downloads gigabytes at first start, an app that needs a dependency that is not a ContainerForge app (broker, GPU), an app that needs Kubernetes, or an app that needs an API key, token or account. The image MUST still build, and you MUST still run it locally as far as it gets. Prefer a weak test (files, a `--version` overlay in `ci/`, ports that do open) over skipping the tests completely. Skip only when the container cannot start without the missing thing. Bypass the test (`x-forgetool.skip` in `docker-compose.yaml` and the matching `settings.yaml` flag) as described in [build-test-protocol.instructions.md](instructions/build-test-protocol.instructions.md#tests-that-cannot-reasonably-run-in-ci), and say in the PR what was not tested and why. A bypass is not allowed when the app is simply broken.
- Do NOT add annotation comments such as `# UNVERIFIED:` or `# narrowed:` to Dockerfiles, start scripts, `docker-bake.hcl`, `docker-compose.yaml`, `healthchecks.yaml`, `container-test.yaml` or `ci/*.yaml`. Put open questions and what was not tested in the PR description instead.
- Use Conventional Commits style for commit messages and PR titles.
- Never commit secrets, tokens, or `.env` files.
- Ignore everything under `porting/` — it is legacy tooling and not part of any agent workflow.
- **`TEST_MODE` for CI tests.** An app MAY read a `TEST_MODE` env var to turn off auth or other security measures that block automated testing. Rules: it is OFF unless explicitly set (unset or `false` means normal, secure behaviour); it MUST NOT be set in the Dockerfile `ENV`, in `docker-compose.yaml` environment defaults, or in `start.sh` defaults; it MUST NOT be the path a user gets by default; and the app's docs/PR notes MUST say what it disables. CI sets it only for testing.
- **`/config` is EMPTY at container start.** It is mounted as a fresh, empty volume. Nothing baked into the image under `/config` is visible at runtime, so any file the app needs there (config, data dirs, keys, venv, seeded app code) MUST be created or copied by `start.sh` on first start. Every test run must start from an empty `/config`.

## Pull requests

- Contributions need a signed [Contributor License Agreement](https://cla-assistant.io/trueforge-org/containerforge). Tell the user when you open a PR or prepare one for them. Only they can sign it, so never sign it for them. The `license/cla` check on the PR shows the status.
- Put `🤖 This PR is AI generated.` in the Notes section of the PR description. Use it instead of a "Generated with ..." line or similar tool attribution.
- Fill in [`PULL_REQUEST_TEMPLATE.md`](PULL_REQUEST_TEMPLATE.md), keeping its sections and checkboxes, and only check the boxes that apply. If you could not build or run the image, say so.

## Two test systems (transitional)

Every app has a legacy set (`settings.yaml` + `container-test.yaml`) and a new set (`docker-compose.yaml` + `healthchecks.yaml` + optional `ci/*.yaml`). Both still work. Edit BOTH sets for anything that exists in both (ports, env, volumes, probes, skips, timeouts), keep the probes in `container-test.yaml` and `healthchecks.yaml` identical, run the legacy command (`--config`) when your forgetool is old and the `--dir` command when it supports it, and never delete the legacy files yet. New apps get both sets until the legacy system is dropped. See [docs/testing-and-healthchecks.md](../docs/testing-and-healthchecks.md).

## Required reading per file type

When you touch any of these files, you MUST first load and follow the matching instruction file:

| Editing this file | Required instructions |
|---|---|
| `apps/**/Dockerfile` | [dockerfile.instructions.md](instructions/dockerfile.instructions.md) |
| `apps/**/docker-bake.hcl` | [docker-bake.instructions.md](instructions/docker-bake.instructions.md) |
| `apps/**/settings.yaml` (legacy) | [settings-yaml.instructions.md](instructions/settings-yaml.instructions.md) |
| `apps/**/container-test.yaml` (legacy) | [container-test.instructions.md](instructions/container-test.instructions.md) |
| `apps/**/docker-compose.yaml` | [docker-compose.instructions.md](instructions/docker-compose.instructions.md) |
| `apps/**/healthchecks.yaml`, `apps/**/ci/*.yaml` | [compose-testing.instructions.md](instructions/compose-testing.instructions.md) |
| `apps/**/start.sh`, `apps/**/entrypoint.sh`, `apps/**/root/**/run` | [start-script.instructions.md](instructions/start-script.instructions.md) |
| Any Python-based app (base `python` / `python`, or `/app/venv` present) | [python-runtime.instructions.md](instructions/python-runtime.instructions.md) |
| Any Go-based app (Go build stage, or base `golang`) | [go-runtime.instructions.md](instructions/go-runtime.instructions.md) |
| Any build/run/test work in `apps/<app>/` (all agents and AI runners) | [build-test-protocol.instructions.md](instructions/build-test-protocol.instructions.md) |

These are the source of truth for runtime model (`/app` vs `/config` vs `/tmp`), `USER apps` rules, read-only-rootfs compatibility, base-image reuse, version alignment, renovate annotations, and per-language venv/build rules. Do NOT restate or reinterpret them here — read them.

## Validation gates (mandatory)

For any build/run/test work in `apps/<app>/`, the build/run/test loop, log success criteria, round limit, PR-mode commit cadence, and the rules for skipped tests are defined in [build-test-protocol.instructions.md](instructions/build-test-protocol.instructions.md). Follow it exactly. Never weaken a test to make it pass — fix the real defect.

## Downstream impact

- Before changing a container image, check whether it is used as a `FROM` base in other Dockerfiles in this repo.
- If a changed image is consumed downstream, document required downstream updates in `apps/<app>/DOWNSTREAM_CHANGES.md`, including:
  - each affected downstream container path,
  - the exact required change,
  - the base-image version where the change is expected, sourced from this app's `docker-bake.hcl` `VERSION` and normalized to `x.y.z`.
- Do NOT document downstream requirements as inline comments in Dockerfiles unless explicitly requested.

## Pre-completion checklist

1. Changes are minimal and app-scoped.
2. The matching instruction files were loaded and followed.
3. `docker-bake.hcl` and `Dockerfile` are version-aligned.
4. Runtime stays rootless and read-only-rootfs compatible.
5. `/config` empty-start behavior works where required.
6. Downstream `FROM` impact is documented in `apps/<app>/DOWNSTREAM_CHANGES.md` when applicable.
7. `docker buildx bake --print` ran for any bake/Dockerfile change.
8. The user was told about the CLA, and the PR description has the AI notice and uses the PR template.
