target "docker-metadata-action" {}

variable "APP" {
  default = "fireshare"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=fireshare-app/fireshare versioning=semver
  default = "2.0.1"
}

variable "MEDIAMTX_VERSION" {
  // renovate: datasource=github-releases depName=bluenviron/mediamtx versioning=semver extractVersion=^v(?<version>.+)$
  default = "1.22.1"
}

variable "LICENSE" {
  default = "GPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/fireshare-app/fireshare"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    MEDIAMTX_VERSION = "${MEDIAMTX_VERSION}"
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
