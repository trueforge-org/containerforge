target "docker-metadata-action" {}

variable "APP" {
  default = "lazylibrarian"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://gitlab.com/LazyLibrarian/LazyLibrarian currentValue=master
  default = "121721baa13feb2dc985de2310bf5fd1758a32bd"
}

variable "LICENSE" {
  default = "AGPL-3.0-or-later"
}

variable "SOURCE" {
  default = "https://lazylibrarian.gitlab.io/"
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
  platforms = [
    "linux/amd64",
    "linux/arm64"
  ]
}
