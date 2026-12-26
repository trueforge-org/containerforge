target "docker-metadata-action" {}

variable "APP" {
  default = "prusaslicer-novnc"
}

variable "VERSION" {
  // The upstream part of PACKAGE_VERSION, without the apt epoch and revision
  default = regex_replace(PACKAGE_VERSION, "^([0-9]+:)?([0-9.]+).*$", "$2")
}

variable "PACKAGE_VERSION" {
  // renovate: datasource=deb depName=prusa-slicer versioning=deb
  default = "2.9.4+dfsg-4"
}

variable "LICENSE" {
  // UNVERIFIED: read the LICENSE file before setting AGPL-3.0-only or -or-later.
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/prusa3d/PrusaSlicer/"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    PACKAGE_VERSION = "${PACKAGE_VERSION}"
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
