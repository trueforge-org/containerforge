target "docker-metadata-action" {}

variable "APP" {
  default = "truecommand"
}

variable "VERSION" {
  // renovate: datasource=docker depName=ixsystems/truecommand versioning=semver
  default = "3.3.0"
}

variable "LICENSE" {
  default = "LicenseRef-Proprietary"
}

variable "SOURCE" {
  default = "https://hub.docker.com/r/ixsystems/truecommand"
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
  // The vendor image is amd64 only (x86_64), so this target is amd64 only
  platforms = [
    "linux/amd64"
  ]
}
