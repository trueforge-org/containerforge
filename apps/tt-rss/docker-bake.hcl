target "docker-metadata-action" {}

variable "APP" {
  default = "tt-rss"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/tt-rss/tt-rss currentValue=main
  default = "a486fbdbdf818e07fe69e435e31ae6ba3b2bce30"
}

variable "LICENSE" {
  default = "GPL-3.0"
}

variable "SOURCE" {
  default = "https://github.com/tt-rss/tt-rss"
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
