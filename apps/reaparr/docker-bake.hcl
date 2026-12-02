target "docker-metadata-action" {}

variable "APP" {
  default = "reaparr"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=Reaparr/Reaparr versioning=semver
  default = "0.40.0"
}

// No checksum is published upstream; this is the sha256 of https://github.com/Reaparr/Reaparr/archive/refs/tags/v${VERSION}.tar.gz as fetched for this version.
variable "REAPARR_SHA256" {
  default = "305e1a98ee955923da2e48a9a2a4f288943b70fc8224cabedb5eabe7e53bf8d3"
}

// renovate: datasource=github-tags depName=gpac/gpac versioning=loose
variable "GPAC_VERSION" {
  default = "26.07.0"
}

// No checksum is published upstream; this is the sha256 of https://github.com/gpac/gpac/archive/refs/tags/v${GPAC_VERSION}.tar.gz as fetched for this version.
variable "GPAC_SHA256" {
  default = "57822c1a74dcb83d76ff1f671e1b4fae2e7614e8194a5adb9f20661e0e9421dd"
}

// UNVERIFIED: GPL-3.0 is shown on the repository page; use GPL-3.0-or-later if the LICENSE header says so.
variable "LICENSE" {
  default = "GPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/Reaparr/Reaparr/"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    REAPARR_SHA256 = "${REAPARR_SHA256}"
    GPAC_VERSION = "${GPAC_VERSION}"
    GPAC_SHA256 = "${GPAC_SHA256}"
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
