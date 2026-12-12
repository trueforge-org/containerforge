target "docker-metadata-action" {}

variable "APP" {
  default = "vocechat-server"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=Privoce/vocechat-server-rust versioning=semver
  default = "0.5.41"
}

variable "LICENSE" {
  default = "LicenseRef-Big-Time-Public-License"
}

variable "SOURCE" {
  default = "https://github.com/Privoce/vocechat-server-rust"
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
