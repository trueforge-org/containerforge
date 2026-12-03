target "docker-metadata-action" {}

variable "APP" {
  default = "mkvtoolnix"
}

variable "VERSION" {
  // NOTE: the MKVToolNix version the apt package provides, not the jlesage wrapper tag.
  // Renovate datasource not confirmed (no apt tracker in this repo).
  default = "104.0"
}

variable "PACKAGE_VERSION" {
  // Full apt version string of mkvtoolnix on resolute (amd64 and arm64), from the repo Packages index at mkvtoolnix.download/ubuntu/dists/resolute/main.
  default = "104.0-0~ubuntu2604bunkus01"
}

variable "LICENSE" {
  // UNVERIFIED: placeholder. MKVToolNix upstream license not confirmed in this draft.
  default = "UNVERIFIED"
}

variable "SOURCE" {
  default = "https://mkvtoolnix.download/"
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
  // arm64 stays out until the arm64 apt line is proven
  platforms = [
    "linux/amd64"
  ]
}
