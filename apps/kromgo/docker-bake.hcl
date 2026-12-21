target "docker-metadata-action" {}

variable "APP" {
  default = "kromgo"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=home-operations/kromgo versioning=semver
  default = "0.16.4"
}

// pnpm version pinned upstream in .mise/config.toml for kromgo 0.16.4.
variable "PNPM_VERSION" {
  // renovate: datasource=npm depName=pnpm versioning=semver
  default = "12.30.1"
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
