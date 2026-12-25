target "docker-metadata-action" {}

variable "APP" {
  default = "postscriptum"
}

variable "VERSION" {
  // renovate: datasource=deb depName=steamcmd registryUrl=https://archive.ubuntu.com/ubuntu?suite=resolute&components=multiverse&binaryArch=i386 versioning=deb extractVersion=^0~(?<version>.+)$
  // No game version exists to pin: the server is installed by SteamCMD at start.
  default = "20180105-5build1"
}

variable "LICENSE" {
  // UNVERIFIED: proprietary game server, no SPDX published. Set with the maintainer before merge.
  default = "AGPL-3.0-or-later"
}

variable "SOURCE" {
  default = "https://www.postscriptum.com/"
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
  // amd64 only: the SteamCMD bootstrap is x86 (linux32) only
  platforms = [
    "linux/amd64"
  ]
}
