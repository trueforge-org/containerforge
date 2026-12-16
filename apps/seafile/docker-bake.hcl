target "docker-metadata-action" {}

variable "APP" {
  default = "seafile"
}

variable "VERSION" {
  // renovate: datasource=docker depName=docker.io/seafileltd/seafile-mc versioning=semver
  default = "14.0.12"
}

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
