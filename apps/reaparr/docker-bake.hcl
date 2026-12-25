target "docker-metadata-action" {}

variable "APP" {
  default = "reaparr"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=Reaparr/Reaparr versioning=semver
  default = "1.0.0"
}

// No checksum is published upstream; this is the sha256 of https://github.com/Reaparr/Reaparr/archive/refs/tags/v${VERSION}.tar.gz as fetched for this version.
variable "GPAC_VERSION" {
  // renovate: datasource=github-tags depName=gpac/gpac versioning=loose
  default = "26.07.0"
}

// No checksum is published upstream; this is the sha256 of https://github.com/gpac/gpac/archive/refs/tags/v${GPAC_VERSION}.tar.gz as fetched for this version.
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
    GPAC_VERSION = "${GPAC_VERSION}"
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
