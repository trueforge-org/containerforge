target "docker-metadata-action" {}

variable "APP" {
  default = "reubah"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/DenDianUgerah/reubah currentValue=main
  default = "47aae9d339a6060b271ad205c8e5d6f1599e0eac"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/DenDianUgerah/reubah"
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
