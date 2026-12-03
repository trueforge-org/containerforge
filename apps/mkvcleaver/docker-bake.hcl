target "docker-metadata-action" {}

variable "APP" {
  default = "mkvcleaver"
}

variable "VERSION" {
  // No renovate datasource tracks MKVCleaver; matches MKVCLEAVER_VERSION in the pinned jlesage/mkvcleaver image.
  default = "0802"
}

variable "LICENSE" {
  // MKVCleaver is closed-source freeware (source zip published, no SPDX licence).
  default = "LicenseRef-MKVCleaver-Freeware"
}

variable "SOURCE" {
  default = "https://blogs.sapib.ca/"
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
    "linux/amd64"
  ]
}
