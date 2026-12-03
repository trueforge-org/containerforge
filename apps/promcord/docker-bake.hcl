target "docker-metadata-action" {}

variable "APP" {
  default = "promcord"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/nimarion/promcord currentValue=master
  // Pinned to the current master commit (2021-11-01). Renovate tracks master.
  default = "d048169ddd6c7aff089a80b37b4422d8e3f8480a"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/nimarion/promcord"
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
