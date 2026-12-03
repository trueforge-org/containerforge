---
description: "container-test.yaml rules: follow the JSON schema of forgetool, prefer real port/HTTP/file assertions, never weaken tests to make them pass."
applyTo: "apps/**/container-test.yaml"
paths:
  - "apps/**/container-test.yaml"
---

# container-test.yaml Rules (apps/**/container-test.yaml)

## Schema

- MUST follow the schema of `forgetool`, in the `# yaml-language-server: $schema=...` header of sibling apps.
- Keep the `# yaml-language-server: $schema=...` header used by sibling apps so editors validate live.

## How the checks run

- The image's `HEALTHCHECK` runs `/healthcheck.sh` (from `include/healthcheck.sh`). That script reads `/container-test.yaml`, which the app's Dockerfile copies in from `apps/<app>/container-test.yaml`.
- Every `tcp` and `http` entry is probed from inside the container on `127.0.0.1`. Docker reports the container healthy only when all of them pass, so a wrong port or path here makes the health wait time out even when the app is up.
- An `http` entry without `statusCode` accepts any 2xx or 3xx. `filePaths` are not checked by `healthcheck.sh`; they belong to the test harness.
- Health starts after the 120s start period. A wait that times out before then can be a timing problem, not a failing probe.
- When a health wait fails, compare each probe with the port and path the app really serves in its logs, before changing the Dockerfile or the base image.

## Real assertions

- Tests MUST exercise actual runtime behavior: open TCP ports declared in `settings.yaml`, HTTP probes where applicable, file/process existence.
- Do NOT weaken or remove assertions to make a failing build pass. Fix the real defect (Dockerfile, start.sh, defaults) instead.

## What the test can't see

- The test runs the image without any environment variables, and it has no key to set them. An image MUST still start without them, so code that only runs when a password is set is not tested at all. Add such files to `filePaths`, and run that path yourself per the build, run and test protocol.
- A port that only opens with an external key or token (for example a tunnel token) MUST NOT get a `tcp` or `http` probe. Check the app's files in `filePaths` instead, and remove the port from `settings.yaml`.
- `tcp` and `http` checks run against the container itself, so they pass when a server only listens on localhost. They do not prove that another container can connect.

## Timeouts

- Use a `timeoutSeconds` value reasonable for the app's startup (look at sibling apps of the same family).

## Coverage minimum

- Every port listed in `settings.yaml` SHOULD have a corresponding `tcp` (or higher-level) probe here.
