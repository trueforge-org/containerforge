---
description: "Dockerfile rules for ContainerForge apps: user/permissions, read-only-rootfs, /app vs /config vs /tmp, COPY --chmod, base image reuse, runtime user switching, downstream FROM consumers."
applyTo: "apps/**/Dockerfile"
paths:
  - "apps/**/Dockerfile"
---

# Dockerfile Rules (apps/**/Dockerfile)

## Runtime user

- The final stage MUST end with `USER apps` (not `apps:apps`).
- Switch to `USER root` only for elevated install steps (e.g. `apt-get`), then switch back.
- Assume upstream base images already run as `USER apps`.

## Filesystem (read-only-rootfs compatible)

- `/app` is read-only at runtime. It MUST contain the application binary/assets and MUST NOT require write access.
- `/config` is persistent storage, MAY be empty at container start. Apps using `ghcr.io/trueforge-org/ubuntu` MUST run correctly with empty `/config`.
- `/tmp` is ephemeral (ramdisk-style) scratch space. ALL build/runtime caches (`GOCACHE`, pip cache, npm cache, scratch) MUST go to `/tmp`, never `/config`.
- Do NOT place temporary caches in `/config` unless persistence is explicitly required.
- System binaries (Go, Python, etc.) MAY live under `/usr/local` so `/app` stays empty for downstream `FROM` consumers.

## Required directives

- MUST include `COPY --chmod=0755 . /` so container tests work. Do NOT remove it unless explicitly requested.
- `include/.dockerignore` is copied into each app's folder during the build, and it is an allow-list. `COPY . /` only copies the paths it lists, such as `start.sh`, `scripts/`, `defaults/`, `etc/` and `health/`. Any other file in the app's folder silently does not reach the image, so put extra files in one of those paths.

## Layout siblings

- `app/`, `etc/`, `defaults/` belong at the same level as `docker-bake.hcl` and SHOULD be used as the runtime copy source.
- `root/` is reserved for run-time copy-to-rootfs only and MUST NOT be touched by agents.

## Base image reuse

- Do NOT re-install packages already provided by the upstream/base image (check before adding `apt-get install`).
- Pinned digests on base images SHOULD be preserved when already present.

## Go in Dockerfiles

- Go binaries MUST be built in a dedicated build stage and copied into the runtime stage with `COPY --from=`.
- Do NOT compile Go in the runtime stage.

## Version alignment

- `ARG VERSION` (and similar) values MUST match the defaults declared in the sibling `docker-bake.hcl`.
- The image MUST contain the version it is tagged with. An unpinned `apt-get install` gets whatever the base image's release has, so pin the package and check it against `VERSION`, as `apps/valkey/Dockerfile` does.

## Downloaded software

- Downloading upstream software during the build is allowed: release archives, prebuilt binaries, source code, and packages from apt, npm, pip, Go modules, Maven, SteamCMD and similar registries. Do not vendor upstream files into `apps/<app>/` to avoid a download.
- Pin every download to the version in `VERSION` (or a pinned ref), so the image contains the version it is tagged with.
- Checksum, hash and signature verification of downloads is optional. A missing checksum is never a reason to stop.
- Do NOT hard-code checksums, hashes, commit SHAs or other SHA-like values for downloads in the Dockerfile, `docker-bake.hcl` or scripts, for example `echo "<sha256>  file.tar.gz" | sha256sum -c` or an `ARG SHA256=...`. Renovate bumps only `VERSION`, so a hard-coded hash breaks the next update.
- If you verify, fetch the checksum file upstream publishes for the same version at build time (for example `SHA256SUMS` or `<file>.sha256` next to the release asset), and check against that.
- Pin downloads by `VERSION` (a release tag), not by a commit SHA. Base image digests that Renovate manages (`FROM image:tag@sha256:...`) are not affected by this rule.
- Download in a build stage, or clean up archives and caches in the same `RUN`, so they do not stay in the final image.
- Downloads at runtime (for example a game server that fetches its files at first start) are allowed when upstream works that way. They go to `/config` or `/tmp`, never to `/app`. See [build-test-protocol.instructions.md](build-test-protocol.instructions.md#tests-that-cannot-reasonably-run-in-ci) for how to test them.

## Licenses

- Ignore upstream licenses. Do not `COPY` LICENSE, NOTICE or other legal files into the image, and do not add steps that fetch or check license text.
