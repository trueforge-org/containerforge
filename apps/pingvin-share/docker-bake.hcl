target "docker-metadata-action" {}

variable "APP" {
  default = "pingvin-share"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=stonith404/pingvin-share versioning=semver
  default = "1.13.0"
}

variable "NODE_VERSION" {
  // renovate: datasource=docker depName=docker.io/library/node versioning=regex:^(?<major>22)\.(?<minor>\d+)\.(?<patch>\d+)$
  default = "22.24.0"
}

variable "LICENSE" {
  default = "BSD-2-Clause"
}

variable "SOURCE" {
  default = "https://github.com/stonith404/pingvin-share"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    NODE_VERSION = "${NODE_VERSION}"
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
