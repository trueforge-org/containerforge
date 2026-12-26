---
description: "docker-bake.hcl rules: VERSION/APP/LICENSE/SOURCE alignment with Dockerfile, renovate annotation comment, image/image-local/image-all targets, and validation via `docker buildx bake --print`."
applyTo: "apps/**/docker-bake.hcl"
paths:
  - "apps/**/docker-bake.hcl"
---

# docker-bake.hcl Rules (apps/**/docker-bake.hcl)

## Alignment

- `VERSION` (and any other `variable` defaults) MUST match what the sibling `Dockerfile` consumes via `ARG`.
- `APP`, `LICENSE`, `SOURCE` MUST be present. `APP` and `SOURCE` MUST match the upstream project.
- Upstream licenses are ignored. Set `LICENSE` to the upstream SPDX id when it is known. An unknown or unverified license is not a failure and not a reason to stop.

## Renovate annotation

- The `VERSION` default MUST be preceded by a renovate datasource comment, unless it is derived from another annotated variable (see below), e.g.:
  ```hcl
  // renovate: datasource=github-releases depName=<owner>/<repo> versioning=semver
  default = "1.2.3"
  ```
- Use `versioning=loose` only when the upstream tags are not strict semver.
- For a package from the Ubuntu 26.04 archive (`apt-get install`), put the annotation on the full apt version and derive `VERSION` from it, so that one update changes both. Leave out `registryUrl`: the shared Renovate config then looks in the release, updates and security suites. Do not use the `repology` datasource, because our Renovate cannot reach it.
  ```hcl
  variable "VERSION" {
    // The upstream part of PACKAGE_VERSION, without the apt epoch and revision
    default = regex_replace(PACKAGE_VERSION, "^([0-9]+:)?([0-9.]+).*$", "$2")
  }

  variable "PACKAGE_VERSION" {
    // renovate: datasource=deb depName=<apt package> versioning=deb
    default = "1:1.2.3-4ubuntu0.1"
  }
  ```

## Required targets

Mirror the layout used by sibling apps:

- `target "docker-metadata-action" {}`
- `target "image"` — sets `args.VERSION` and OCI labels (`org.opencontainers.image.source`, `.licenses`).
- `target "image-local"` — inherits `image`, `output = ["type=docker"]`, tagged `${APP}:${VERSION}`.
- `target "image-all"` — inherits `image`, multi-arch (`linux/amd64`, `linux/arm64`).
- `group "default" { targets = ["image-local"] }`.

## Validation (mandatory before commit)

From the app directory:

```sh
docker buildx bake --print
```

Must succeed for any change to this file or the sibling Dockerfile.
