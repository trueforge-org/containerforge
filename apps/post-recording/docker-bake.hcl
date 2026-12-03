target "docker-metadata-action" {}

variable "APP" {
  default = "post-recording"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=erikkaashoek/Comskip versioning=loose extractVersion=^V(?<version>.+)$
  default = "0.83"
}

// No checksum is published upstream. This is the sha256 of the GitHub tag archive V0.83 (computed from that archive, not from a release asset).
variable "COMSKIP_SHA256" {
  default = "bd90d7922916e0b04ea9f3426ea7747d347f218f3f915fb4d251961d0730876e"
}

// comchap is not versioned and has no release. Pinned to the master HEAD of BrettSheleski/comchap.
variable "COMCHAP_COMMIT" {
  default = "dd7db30c258e965f282ac78825971dd0703a031e"
}

// UNVERIFIED: confirm from the LICENSE file of the Comskip tarball.
variable "LICENSE" {
  default = "GPL-2.0-or-later"
}

variable "SOURCE" {
  default = "https://github.com/erikkaashoek/Comskip/"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    COMSKIP_SHA256 = "${COMSKIP_SHA256}"
    COMCHAP_COMMIT = "${COMCHAP_COMMIT}"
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
