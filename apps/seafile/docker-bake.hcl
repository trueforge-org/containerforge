target "docker-metadata-action" {}

variable "APP" {
  default = "seafile"
}

variable "VERSION" {
  // renovate: datasource=github-tags depName=haiwen/seafile-server versioning=loose extractVersion=^v(?<version>\d+\.\d+\.\d+)-server$
  default = "14.0.11"
}

// UNVERIFIED: AGPL-3.0-only vs AGPL-3.0-or-later; confirm against the repository license.
variable "LICENSE" {
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/haiwen/seafile-server"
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

// amd64 only: seafileltd/seafile-mc:14.0.11 publishes no linux/arm64 manifest, and the server binaries copied from it are x86_64.
target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64"
  ]
}
