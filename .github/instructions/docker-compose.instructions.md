---
description: "docker-compose.yaml rules for ContainerForge apps: the file is both the user-facing example and the base for container tests. Covers ports, env, volumes, dependencies, secrets, x-forgetool and alignment with the Dockerfile, healthchecks.yaml, and start.sh."
applyTo: "apps/*/docker-compose.yaml"
paths:
  - "apps/*/docker-compose.yaml"
---

# docker-compose.yaml Rules (apps/*/docker-compose.yaml)

`docker-compose.yaml` is a normal, runnable compose file. It is published on the website as the example for users, and it is also the base that container tests start (plus one `ci/*.yaml` overlay per scenario). Write it for users first. Tests-only changes belong in `ci/`. This file is the source of truth for the new system. The legacy `settings.yaml` still exists next to it for the older pinned forgetool: change ports, env, volumes, dependencies and skip reasons in BOTH, and do not delete `settings.yaml` yet. Legacy rules: `settings-yaml.instructions.md`.

## Schema header

- MUST start with the schema header used by sibling apps:
  ```yaml
  # yaml-language-server: $schema=https://raw.githubusercontent.com/trueforge-org/forgetool/refs/heads/main/schemas/compose-forgetool.schema.json
  ```
- MUST set `x-forgetool.upstream-env-url` to the upstream project URL (same as `SOURCE` in `docker-bake.hcl`).
- `docker compose` ignores `x-forgetool`, so the file stays valid for users.

## Required sections

- The app service is the service named like the app directory (override with `x-forgetool.service`). Its `image:` is the published `ghcr.io/trueforge-org/<app>:rolling`. Tests swap in the image under test, so never point it at anything else. Images in this file and in `ci/*.yaml` use a tag only (`:rolling`), never an `@sha256:` digest pin, including dependency services.
- `ports`: every port the container exposes, bound to `127.0.0.1` where it makes sense, for example `"127.0.0.1:2283:2283"`.
- `environment`: every env var the app reads, with defaults that match what `start.sh` and the upstream app expect.
- `volumes`: every mountable path. `/config` MUST be listed when the app persists state, as a bind mount below `/mnt/tank/apps/<app>/` (tests replace it with an empty temp dir).
- Resources and hardening are native compose fields, written once: `cap_drop: [ALL]`, `cap_add`, `privileged`, `group_add: ["568"]`, `shm_size`, `deploy.resources`, `read_only`, `tmpfs`. Do not add a field the app does not need.
- `restart: unless-stopped` for users. Tests turn it into `"no"`.

## Dependencies

- A database, cache or other service that exists as a ContainerForge app is a normal service in the same file, with `depends_on: {<dep>: {condition: service_healthy}}` on the app. Containerforge images declare a `HEALTHCHECK`, so no `healthcheck:` is needed. A third-party image MUST declare its own.
- Wire the connection: host (the service name), user, database and password in `environment` on both sides. Do not leave a dependency unconnected.
- Secrets use `${VAR:-changeme}`. The default is a public example, not a secret. Use the same variable on both sides of a connection, for example `${IMMICH_DB_PASSWORD:-changeme}` for both the app and `postgresql`.
- Optional dependencies (an app that works with or without valkey) are commented-out service blocks. If they should be tested, add a `ci/with-<dep>.yaml` overlay that enables them.
- Dependencies run from their published images in tests. Only the app's own image (and any service from the same repository) is replaced.

## x-forgetool

| Key | Use |
| --- | --- |
| `service` | App service name when it differs from the directory name. |
| `skip` | Reason string. CI skips the scenarios and reports the reason. Set it to `""` in a ci file to run that scenario anyway. |
| `upstream-env-url` | Upstream project URL. |
| `test.mode` | `service` (default) or `oneshot`. |
| `test.timeoutSeconds` | Whole-scenario timeout. |
| `test.expectedOutput`, `test.exitCode` | `oneshot` only. |

- `skip` is the new-system equivalent of `skip-container-tests` and `requires-kubernetes` in `settings.yaml` (and of `dependencies` when those are not wired). Keep both in sync while both exist: the legacy CI path reads the `settings.yaml` flags, the new path reads `skip`. Use it only as a last resort, for an app whose container cannot start in CI: Kubernetes only, an external API key, token or account, a huge runtime download (such as a game server that fetches gigabytes at first start), or hardware CI does not have. When the app starts without the missing thing, a weak test in `healthchecks.yaml` and `ci/` is preferred over this key (see `build-test-protocol.instructions.md`).
- A dependency that exists as a ContainerForge app is NOT a reason to skip. Wire it as a service.
- Verify first that the image builds and starts (build, run, parse logs per `build-test-protocol.instructions.md`), then set `skip` instead of weakening the tests. Say in the PR notes what was verified locally and why the tests are skipped.
- Apps migrated mechanically that still carry `skip: "dependencies not wired yet: ..."` are work to do: connect the app and its dependencies, confirm the stack starts, then remove the `skip`.
- A skipped run still passes the `test` job, and no `tested-pr` tag is created for that digest.

## Cross-file alignment

- Every published port MUST have a matching probe in the sibling `healthchecks.yaml`.
- Every `environment` name SHOULD be referenced or defaulted in `start.sh` (or the app itself).
- A `volumes` target MUST match what the Dockerfile and `start.sh` actually use (typically `/config`).
- An env var that is required for the app to start MUST have a non-empty value here or be generated/handled by `start.sh` on first run.
- `docker-compose.yaml` and `ci/` never end up in the image: `include/.dockerignore` is an allow-list that only lets `healthchecks.yaml` (and the legacy `container-test.yaml`) through. Do not add them to the Dockerfile `COPY` or change that list.

## Discipline

- Do NOT invent env vars that the app does not actually read.
- Do NOT publish ports the container does not actually open.
- Do NOT add annotation comments such as `# narrowed:` or `# UNVERIFIED:`. Put open questions in the PR description.
- Keep entries sorted/grouped consistently with sibling apps of the same family.
