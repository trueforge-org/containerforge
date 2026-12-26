target "docker-metadata-action" {}

variable "APP" {
  default = "channels-dvr"
}

variable "VERSION" {
  // renovate: datasource=custom.channels-dvr depName=channels-dvr versioning=regex:^(?<minor>\d{4})\.(?<patch>\d{2})\.(?<build>\d{2})\.(?<revision>\d{4})$
  // The datasource reads https://cdn.channelsdvr.net/dvr/latest.txt and is defined in trueforge-org/renovate-config.
  default = "2026.12.20.0521"
}

variable "LICENSE" {
  default = "LicenseRef-Proprietary"
}

variable "SOURCE" {
  default = "https://getchannels.com/dvr-server/"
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
