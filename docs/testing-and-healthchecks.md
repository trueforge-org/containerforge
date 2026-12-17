# Testing and healthchecks

How ContainerForge tests images and how container healthchecks work. Tests are docker-compose scenarios, run by [forgetool](https://github.com/trueforge-org/forgetool). The model mirrors TrueCharts: `values.yaml` plus `ci/*-values.yaml` there, `docker-compose.yaml` plus `ci/*.yaml` here.

## Overview

1. A PR build bakes each changed app per architecture and merges the result into a `sandbox` tag.
2. CI runs `forgetool containers test --image <image> --dir apps/<app>`. forgetool starts the compose stack of each scenario with the image under test and checks the probes in `healthchecks.yaml`.
3. Releases (push to `main`) rebuild, push, attest and sign. They do not run tests.
4. At runtime the image `HEALTHCHECK` runs `/healthcheck.sh` (`include/healthcheck.sh`, to be replaced by the `forge-healthcheck` Go binary built from the same `pkg/healthcheck` code that forgetool uses). It reads `/healthchecks.yaml`. The `ubuntu` base image already ships the `forge-healthcheck` binary at `/forge-healthcheck` (the pinned forgetool release, matching the build architecture), so images built on it inherit it.

## Which system runs

Every `apps/<app>/` carries two file sets side by side:

- **Legacy:** `settings.yaml` + `container-test.yaml`. Run by older forgetool with `forgetool containers test --image <image> --config apps/<app>/container-test.yaml`. The base-image `healthcheck.sh` reads `/healthchecks.yaml` first and falls back to `/container-test.yaml`.
- **New:** `docker-compose.yaml` + `healthchecks.yaml` + optional `ci/*.yaml`. Run with `forgetool containers test --image <image> --dir apps/<app>`.

CI (`.github/actions/app-tests`) uses `--dir` when the pinned forgetool supports it AND the app has a `docker-compose.yaml`. Otherwise it runs the legacy test and applies the legacy skip rules from `settings.yaml` (`dependencies`, `requires-kubernetes`, `skip-container-tests`). The new system's skip is `x-forgetool.skip` in the compose files. The legacy files are removed in a later cleanup, once the pinned forgetool supports `--dir` and all apps are verified. Until then never delete them. New apps get both sets.

## Keeping both in sync

Edit both sets for anything that exists in both. The lint enforces a complete set of at least one system per app, and that the probe sections of the two files are identical while both exist.

| Topic | Legacy | New |
| --- | --- | --- |
| Probes (`http`, `tcp`, `healthCommands`, `filePaths`) | `container-test.yaml` | `healthchecks.yaml` (MUST be identical) |
| Skip reasons | `settings.yaml` flags (`dependencies`, `requires-kubernetes`, `skip-container-tests`) | `x-forgetool.skip` |
| Timeouts | `container-test.yaml` `timeoutSeconds` | `x-forgetool.test.timeoutSeconds` |
| Runners | `runners` / `mainRunner` | `ci/` overlays |
| Ports, env, volumes, dependencies | `settings.yaml` | `docker-compose.yaml` |

## Layout

```text
apps/<app>/
  Dockerfile
  docker-bake.hcl
  start.sh
  docker-compose.yaml   # runnable user-facing example AND the test base
  healthchecks.yaml     # probes only
  settings.yaml         # legacy, kept for now
  container-test.yaml   # legacy, kept for now (probes identical to healthchecks.yaml)
  ci/                   # optional scenario overlays
    version.yaml
    readonly.yaml
```

`docker-compose.yaml` and `ci/` never end up in an image: `include/.dockerignore` is an allow-list that lets `healthchecks.yaml` and the legacy `container-test.yaml` through, and nothing else from this list. The website embeds the real `docker-compose.yaml` on the app's Docker-Compose page.

## Scenarios

- Each file in `ci/` is a scenario: base + that file, run as its own compose project.
- With no `ci/` files, the base alone is the single scenario. When `ci/` has files, the bare base is not run separately (the TrueCharts rule).
- Overlays use normal compose merge semantics, as in `docker compose -f docker-compose.yaml -f ci/x.yaml`. `x-forgetool` is deep-merged separately: maps merge, lists and scalars replace.
- The image under test replaces the app service's image, and the image of any service built from the same containerforge repo. Other dependencies (postgresql, valkey, ...) run from their published images.
- Dependencies are normal services with `depends_on: condition: service_healthy`. Secrets use `${VAR:-changeme}`, and the value must be identical on both sides of a connection.
- Modes: `service` (default) starts the stack, waits for healthy and runs the probes. `oneshot` runs the app service to completion and checks `expectedOutput` and `exitCode`. Use `entrypoint:` and `command:` in the overlay for the command.

Example one-off check, `ci/version.yaml`:

```yaml
services:
  affine:
    entrypoint: [node]
    command: [--version]
x-forgetool:
  test:
    mode: oneshot
```

### Test-mode transform

Before starting a scenario, forgetool changes the project (users never see this): `container_name` is removed, `restart` becomes `"no"`, published ports are randomised, absolute host bind mounts become empty temp dirs owned by 568:568 (existing files and read-only mounts are kept), and cpu limits are dropped. `--render` shows the result.

## x-forgetool reference

| Key | Meaning |
| --- | --- |
| `service` | App service name. Default: the directory name. |
| `skip` | Reason string. The scenarios are skipped and the reason is reported. An empty string in a `ci/` file un-skips. New-system equivalent of `skip-container-tests` and `requires-kubernetes` in `settings.yaml`. |
| `upstream-env-url` | Upstream URL, used by the website. |
| `test.mode` | `service` (default) or `oneshot`. |
| `test.timeoutSeconds` | Whole-scenario timeout. |
| `test.expectedOutput` | Substring expected in the output (`oneshot` only). |
| `test.exitCode` | Expected exit code (`oneshot` only). |

Compose ignores `x-*` keys. Schema: `schemas/compose-forgetool.schema.json` in forgetool.

## healthchecks.yaml reference

| Key | Shape |
| --- | --- |
| `http` | `[{port, path, statusCode}]` |
| `tcp` | `[{port}]` |
| `healthCommands` | `[{command, expectedExitCode, expectedContent, matchContent}]` |
| `filePaths` | `[path, ...]` |

- The in-container `HEALTHCHECK` and the tests read the same file.
- The container `HEALTHCHECK` runs the probes inside the container against `127.0.0.1`. The tests reach `tcp` and `http` ports from the host through the published port, so the app must listen on all interfaces, not only on localhost. `HEALTHCHECK_PORT_<port>=<actual>` overrides a probed port for the container `HEALTHCHECK`.
- An `http` entry without `statusCode` accepts any 2xx or 3xx.
- `filePaths` are only start-up waits in tests. They are not part of the container `HEALTHCHECK`.
- With no probes, the `HEALTHCHECK` only checks that the main process is alive.
- Schema: `schemas/healthchecks.schema.json` in forgetool.

## Running locally

A Docker daemon is needed (except for `--render`).

```sh
forgetool containers test --image ghcr.io/trueforge-org/<app>:<tag> --dir apps/<app>
forgetool containers test --image ... --dir apps/<app> --scenario version   # one scenario
forgetool containers test --image ... --dir apps/<app> --render             # print the compose projects, no Docker
```

Pipe a rendered project to `docker compose -f - up` to reproduce a failure by hand. `--env KEY=VALUE` feeds compose interpolation. The build, run and test loop for agents is in [`.github/instructions/build-test-protocol.instructions.md`](../.github/instructions/build-test-protocol.instructions.md).

## Legacy-to-new mapping

The legacy layout has `settings.yaml` and a single-container `container-test.yaml`. `forgetool containers migrate-compose --apps-dir apps` converts an app to the new files. It keeps the legacy files unless `--remove-legacy` is passed, and we do not pass it yet.

| Legacy | New |
| --- | --- |
| `settings.yaml` `env`, `ports`, `volumes` | compose `environment`, `ports`, `volumes` |
| `cap_add`, `privileged`, `shm_size`, `resources` | same-named compose fields |
| `dependencies` | extra services with `depends_on: condition: service_healthy` |
| `opt_dependencies` | commented service blocks, or a `ci/` overlay that enables them |
| `skip-container-tests`, `requires-kubernetes` | `x-forgetool.skip: "<reason>"` |
| `upstream_env_url` | `x-forgetool.upstream-env-url` |
| `runners`, `mainRunner` | `ci/` overlays (`oneshot` with `expectedOutput`/`exitCode` for one-off commands, native `entrypoint`/`command`; a service-mode overlay for a customised main run) |
| `mainRunner.enabled: false` | no service scenario |
| `mounts` | compose `volumes` |
| `readOnlyRootfs` | `read_only: true` |
| `timeoutSeconds` | `x-forgetool.test.timeoutSeconds` |
| `container-test.yaml` probes | `healthchecks.yaml` |

Apps migrated mechanically with dependencies carry `x-forgetool.skip: "dependencies not wired yet: ..."`. The work per app: wire env (host, user, password) between the app and its dependency services, confirm the stack starts, remove the `skip`, and widen `healthchecks.yaml` now that the dependencies exist.

## Troubleshooting

- **Health wait times out although the app is up.** A probe port or path is wrong. Compare the probes with what the logs show the app serving. Health starts after the 120s start period.
- **Scenario skipped.** Look for `x-forgetool.skip` in the base or the overlay.
- **App cannot reach its database.** The host is the service name, and the password variable must be identical on both services.
- **Dependency never becomes healthy.** A third-party image needs its own `healthcheck:`.
- **Permission errors on `/config`.** Test bind mounts are empty temp dirs owned by 568:568. The app must create what it needs on first start.
- **Works with `docker compose up`, fails in tests.** Check the test-mode transform with `--render`: ports are randomised and host paths replaced.
- **Passes in the container `HEALTHCHECK`, fails in the tests.** The tests connect through the published port. A server that only listens on `127.0.0.1` passes the `HEALTHCHECK` but cannot be reached from the host; make it listen on `0.0.0.0`.
