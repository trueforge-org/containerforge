target "docker-metadata-action" {}

variable "APP" {
  default = "send"
}

variable "VERSION" {
  // renovate: datasource=gitlab-tags depName=timvisee/send versioning=semver extractVersion=^v(?<version>.+)$
  // The upstream publishes no releases, only version tags.
  default = "3.5.1"
}

variable "LICENSE" {
  // MPL-2.0, confirmed against the LICENSE file at the pinned commit.
  default = "MPL-2.0"
}

variable "SOURCE" {
  default = "https://gitlab.com/timvisee/send"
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
