target "docker-metadata-action" {}

variable "APP" {
  default = "kromgo"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=home-operations/kromgo versioning=semver
  default = "0.16.4"
}

variable "PNPM_VERSION" {
  // renovate: datasource=npm depName=pnpm versioning=semver
  // Pinned upstream in .mise/config.toml (pnpm = "12.18.0") for kromgo 0.16.4.
  default = "12.18.0"
}

variable "KROMGO_SHA256" {
  // sha256 of https://github.com/home-operations/kromgo/archive/refs/tags/0.16.4.tar.gz
  // No checksum is published upstream; computed from the tag tarball.
  default = "e2f5e2db6a5d174cb3b7d305da5d55d88f5ccf95f914b0b324a5a0deb32aecf3"
}

variable "LICENSE" {
  // UNVERIFIED: confirm -only or -or-later against the LICENSE file
  default = "AGPL-3.0"
}

variable "SOURCE" {
  default = "https://github.com/home-operations/kromgo"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    PNPM_VERSION = "${PNPM_VERSION}"
    KROMGO_SHA256 = "${KROMGO_SHA256}"
  }
  labels = {
    "org.opencontainers.image.source" = "${SOURCE}"
    "org.opencontainers.image.licenses" = "${LICENSE}"
  }
}

target "image-local" {
  inherits = ["image"]
  output = ["type=docker"]
  tags = ["${APP}:${VERSION}"]
}

target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
