target "docker-metadata-action" {}

variable "APP" {
  default = "send"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://gitlab.com/timvisee/send currentValue=master
  // Pinned to the tip of master (2026-12-02). The upstream publishes no releases, so a commit SHA is the only pin available.
  default = "28669473202fa5e933b401c3bb5adec9c8701bb5"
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
