target "docker-metadata-action" {}

variable "APP" {
  default = "sinusbot"
}

variable "VERSION" {
  // No Renovate lookup: upstream publishes no version list.
  default = "1.1h"
}

variable "LICENSE" {
  // UNVERIFIED: closed-source vendor licence. Linux use needs a TeamSpeak licence or a hosting provider.
  default = "UNVERIFIED"
}

variable "SOURCE" {
  default = "https://github.com/gamer92000/sinusbot-docker"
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

// amd64 only: the vendor binary has no arm64 build. The Dockerfile refuses other arches.
target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64"
  ]
}
