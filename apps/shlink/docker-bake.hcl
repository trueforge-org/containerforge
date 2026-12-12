target "docker-metadata-action" {}

variable "APP" {
  default = "shlink"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=shlinkio/shlink versioning=semver
  default = "5.1.9"
}

variable "RR_VERSION" {
  // renovate: datasource=github-releases depName=roadrunner-server/roadrunner versioning=semver
  default = "3.0.1"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/shlinkio/shlink"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    RR_VERSION = "${RR_VERSION}"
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
