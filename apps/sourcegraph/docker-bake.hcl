target "docker-metadata-action" {}

variable "APP" {
  default = "sourcegraph"
}

variable "VERSION" {
  // renovate: datasource=docker depName=docker.io/sourcegraph/server versioning=loose
  default = "00505_2018-09-28_bf9c8d4"
}

variable "LICENSE" {
  default = "LicenseRef-Proprietary"
}

variable "SOURCE" {
  default = "https://hub.docker.com/r/sourcegraph/server"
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

// amd64 only: the upstream sourcegraph/server image is amd64 only.
target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64"
  ]
}
