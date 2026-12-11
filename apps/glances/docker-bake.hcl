target "docker-metadata-action" {}

variable "APP" {
  default = "glances"
}

variable "VERSION" {
  // renovate: datasource=pypi depName=glances
  default = "4.5.10"
}

variable "LICENSE" {
  default = "LGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/nicolargo/glances"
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
