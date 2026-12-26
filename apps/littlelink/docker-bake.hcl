target "docker-metadata-action" {}

variable "APP" {
  default = "littlelink"
}

// UNVERIFIED: no releases upstream. Pinned by commit SHA of techno-tim/littlelink-server.
variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/techno-tim/littlelink-server currentValue=main
  default = "b4b4c4ed2b8907493453513bbe44196c7035daef"
}

// UNVERIFIED: MIT is confirmed for timothystewart6/littlelink-server only, not for the techno-tim fork.
variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/techno-tim/littlelink-server"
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
