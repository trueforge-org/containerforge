target "docker-metadata-action" {}

variable "APP" {
  default = "mediagoblin"
}

variable "VERSION" {
  // renovate: datasource=git-tags depName=mediagoblin packageName=https://git.sr.ht/~mediagoblin/mediagoblin extractVersion=^v(?<version>\d+\.\d+\.\d+)$ versioning=semver
  // UNVERIFIED: Renovate can list sr.ht tags. Release candidates are excluded by the regex.
  default = "0.15.0"
}

variable "LICENSE" {
  default = "AGPL-3.0-or-later"
}

variable "SOURCE" {
  default = "https://git.sr.ht/~mediagoblin/mediagoblin"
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
