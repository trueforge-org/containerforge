target "docker-metadata-action" {}

variable "APP" {
  default = "wisemapping"
}

variable "VERSION" {
  // renovate: datasource=github-tags depName=wisemapping/wisemapping-frontend versioning=loose
  default = "7.0.0"
}

variable "LICENSE" {
  default = "LicenseRef-WiseMapping-WPL-1.0"
}

variable "SOURCE" {
  default = "https://github.com/wisemapping/wisemapping-open-source/"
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
