---
description: "settings.yaml rules for ContainerForge apps: schema header, ports/env/volumes/dependencies declarations, and alignment with Dockerfile, container-test.yaml, and start.sh."
applyTo: "apps/**/settings.yaml"
paths:
  - "apps/**/settings.yaml"
---

> **Transitional:** this file covers the legacy test system. While it still exists, the same facts must also be reflected in the compose files (see `compose-testing.instructions.md` and `docker-compose.instructions.md`). While both exist, the probes (`http`, `tcp`, `healthCommands`, `filePaths`) in `container-test.yaml` and `healthchecks.yaml` must stay identical: edit both.


# settings.yaml Rules (apps/**/settings.yaml)

## Schema header

- MUST start with the schema header used by sibling apps:
  ```yaml
  # yaml-language-server: $schema=https://raw.githubusercontent.com/trueforge-org/forgetool/refs/heads/main/schemas/container-settings.schema.json
  schema_version: 1
  ```
- MUST set `upstream_env_url` to the upstream project URL (same as `SOURCE` in `docker-bake.hcl`).

## Required sections

- `ports`: every port the container exposes, with `port`, `protocol`, `required`.
- `env`: every env var the app reads, with `name`, `default`, `required`. Defaults MUST match what `start.sh` and the upstream app expect.
- `volumes`: every mountable path. `/config` MUST be listed when the app persists state.
- `dependencies`: list other ContainerForge apps required at runtime (e.g. `postgresql`, `mariadb`).
- `requires-kubernetes`: optional boolean, default `false`. Set it to `true` when the app can run only on Kubernetes. Container tests run on plain docker, so CI skips them for these apps.
  Do not use it for anything other than Kubernetes. If the app needs a database or another service that exists as a ContainerForge app (for example `postgresql`, `mariadb`, `valkey`), list it under `dependencies:` instead.
- `skip-container-tests`: optional boolean, default `false`. CI skips the container tests when it is `true`. Use it only as a last resort, for an app whose container cannot start in CI for another reason: it needs an external API key, token or account that CI cannot provide, a huge runtime download (such as a game server that fetches gigabytes at first start), or hardware CI does not have. When the app starts without the missing thing, a weak test in `container-test.yaml` is preferred over this flag (see `build-test-protocol.instructions.md`).
  For `requires-kubernetes` and `skip-container-tests`: verify first that the image builds and starts (build, run, parse logs per `build-test-protocol.instructions.md`), then set the flag so CI skips the container tests instead of weakening them. Say in the PR notes what was verified locally and why the tests are skipped.

## CI test skipping

- The `plan` job in `.github/workflows/app-builder.yaml` skips container tests when `dependencies:` has at least one entry, when `requires-kubernetes: true`, or when `skip-container-tests: true`.
- For an app that needs a database or another service available as a ContainerForge app, list it under `dependencies:` (this skips the tests). Use `requires-kubernetes: true` only for an app that needs Kubernetes. Use `skip-container-tests: true` for an app that cannot start without an external API key, token or account, a huge runtime download, hardware, or something else no ContainerForge app provides. Run the container locally first and record the result in the PR notes. Do not use it to hide a real crash, and keep real assertions in `container-test.yaml`.
- A skipped run still passes the `test` job, and no `tested-pr` tag is created for that digest.

## Cross-file alignment

- Every `ports[].port` MUST have a matching probe in the sibling `container-test.yaml`.
- Every `env[].name` SHOULD be referenced or defaulted in `start.sh` (or the app itself).
- `volumes[].path` MUST match what the Dockerfile and `start.sh` actually use (typically `/config`).
- `required: true` env vars MUST either have a non-empty `default` or be generated/handled by `start.sh` on first run.

## Discipline

- Do NOT invent env vars that the app does not actually read.
- Do NOT list ports the container does not actually open.
- Keep entries sorted/grouped consistently with sibling apps of the same family.
