target "docker-metadata-action" {}

variable "APP" {
  default = "sonsoftheforest"
}

variable "VERSION" {
  // No game version exists to pin, so this is the version of the steamcmd package.
  // renovate: datasource=deb depName=steamcmd registryUrl=https://archive.ubuntu.com/ubuntu?suite=resolute&components=multiverse&binaryArch=i386 versioning=deb extractVersion=^0~(?<version>.+)$
  default = "20180105-5build1"
}

variable "LICENSE" {
  // UNVERIFIED: no license found for the server or for Wine-hosted binaries
  default = "LicenseRef-Proprietary"
}

variable "SOURCE" {
  default = "https://store.steampowered.com/app/1326470/"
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
  // amd64 only: the server runs under Wine on an amd64 base
  platforms = [
    "linux/amd64"
  ]
}
