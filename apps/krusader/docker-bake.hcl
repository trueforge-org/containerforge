target "docker-metadata-action" {}

variable "APP" {
  default = "krusader"
}

variable "VERSION" {
  // renovate: datasource=repology depName=ubuntu_26_04/krusader versioning=loose
  default = "2.9.0"
}

variable "PACKAGE_VERSION" {
  // Full apt version string from the Ubuntu 26.04 (resolute) archive, packages.ubuntu.com/resolute/krusader.
  default = "2:2.9.0-2build2"
}

variable "LICENSE" {
  // Ubuntu copyright file for krusader: GPL-2.0-or-later for the main source files.
  default = "GPL-2.0-or-later"
}

variable "SOURCE" {
  default = "https://github.com/KDE/krusader"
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
