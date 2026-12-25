target "docker-metadata-action" {}

variable "APP" {
  default = "sdtd"
}

variable "VERSION" {
  // renovate: datasource=deb depName=steamcmd registryUrl=https://archive.ubuntu.com/ubuntu?suite=resolute&components=multiverse&binaryArch=i386 versioning=deb extractVersion=^0~(?<version>.+)$
  default = "20180105-5build1"
}

variable "LICENSE" {
  // UNVERIFIED: the server is proprietary. This is the license of the base image contents (apps/steamcmd).
  default = "AGPL-3.0-or-later"
}

variable "SOURCE" {
  default = "https://store.steampowered.com/app/294420/"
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
    "linux/amd64"
  ]
}
