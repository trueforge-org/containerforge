target "docker-metadata-action" {}

variable "APP" {
  default = "cloud9"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/c9/core currentValue=master
  default = "7e1ac98f51b85e8bed401c593774ef73ada3cd07"
}

variable "LICENSE" {
  default = "LicenseRef-Cloud9-SDK-Non-Commercial"
}

variable "SOURCE" {
  default = "https://github.com/c9/core"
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
