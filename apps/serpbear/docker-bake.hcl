target "docker-metadata-action" {}

variable "APP" {
  default = "serpbear"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=towfiqi/serpbear versioning=semver
  default = "3.1.2"
}

variable "SERPBEAR_SHA256" {
  default = "f359a79d7a35a6aae65ae8c1092a7e5da09b5a78edb76948aa8135f652bbd16c"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/towfiqi/serpbear"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SERPBEAR_SHA256 = "${SERPBEAR_SHA256}"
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
