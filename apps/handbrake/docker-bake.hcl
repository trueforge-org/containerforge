target "docker-metadata-action" {}

variable "APP" {
  default = "handbrake"
}

variable "VERSION" {
  // renovate: datasource=deb depName=handbrake-cli registryUrl=https://archive.ubuntu.com/ubuntu?suite=resolute&components=universe&binaryArch=amd64 versioning=loose extractVersion=^(?<version>\d+\.\d+\.\d+)
  // The version of the Ubuntu 26.04 package.
  default = "1.11.0"
}

variable "LICENSE" {
  default = "GPL-2.0-only"
}

variable "SOURCE" {
  default = "https://github.com/HandBrake/HandBrake"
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
