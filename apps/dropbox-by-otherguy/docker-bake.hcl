target "docker-metadata-action" {}

variable "APP" {
  default = "dropbox-by-otherguy"
}

variable "VERSION" {
  default = "2026-11-23"
}

variable "LICENSE" {
  default = "LicenseRef-Dropbox-Proprietary"
}

variable "SOURCE" {
  default = "https://www.dropbox.com/install"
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
  // The Dropbox Linux daemon is only downloaded for x86_64, so no arm64 build.
  platforms = [
    "linux/amd64"
  ]
}
