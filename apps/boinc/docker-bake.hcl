target "docker-metadata-action" {}

variable "APP" {
  default = "boinc"
}

variable "VERSION" {
  // renovate: UNVERIFIED datasource for an Ubuntu archive pin; placeholder until confirmed
  // Upstream client version of boinc-client in the ubuntu 26.04 (resolute) archive
  default = "8.2.9"
}

variable "BOINC_VERSION" {
  default = "8.2.9+dfsg-1build1" // apt version string for boinc-client on 26.04 (amd64 and arm64), must match VERSION
}

variable "LICENSE" {
  default = "LGPL-3.0-or-later"
}

variable "SOURCE" {
  default = "https://github.com/BOINC/boinc"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    BOINC_VERSION = "${BOINC_VERSION}"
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
