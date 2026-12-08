target "docker-metadata-action" {}

variable "APP" {
  default = "misskey"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=misskey-dev/misskey versioning=loose
  default = "2026.11.1"
}

variable "SRC_SHA256" {
  // sha256 of https://github.com/misskey-dev/misskey/archive/refs/tags/2026.11.1.tar.gz (computed locally; GitHub publishes no checksum). Bump by hand with VERSION.
  default = "66a1eb8f952f073090fbb05335b234bdc1f874696c0e00dca337fe7c47a8a4d4"
}

variable "LICENSE" {
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/misskey-dev/misskey"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SRC_SHA256 = "${SRC_SHA256}"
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
