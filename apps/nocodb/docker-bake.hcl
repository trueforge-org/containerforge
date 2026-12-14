target "docker-metadata-action" {}

variable "APP" {
  default = "nocodb"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=nocodb/nocodb versioning=loose
  default = "2026.06.1"
}

// UNVERIFIED as a registered SPDX id. NocoDB uses the Sustainable Use License 1.0 (source-available, not OSI). Redistribution needs maintainer review.
variable "LICENSE" {
  default = "LicenseRef-Sustainable-Use-1.0"
}

variable "SOURCE" {
  default = "https://github.com/nocodb/nocodb"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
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
