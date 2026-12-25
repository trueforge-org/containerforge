target "docker-metadata-action" {}

variable "APP" {
  default = "spaceengineers"
}

variable "VERSION" {
  // renovate: datasource=deb depName=wine registryUrl=https://archive.ubuntu.com/ubuntu?suite=resolute&components=universe&binaryArch=amd64 versioning=deb
  default = "10.0~repack-12ubuntu1"
}

variable "LICENSE" {
  // Wine is LGPL-2.1-or-later. The game server is proprietary and downloaded at runtime, not in the image.
  default = "LGPL-2.1-or-later"
}

variable "SOURCE" {
  default = "https://www.spaceengineersgame.com/"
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
  // Docker tags cannot contain "~", so it is replaced. The VERSION build arg stays exact for apt.
  tags = ["${APP}:${replace(VERSION, "~", "-")}"]
}

target "image-all" {
  inherits = ["image"]
  // amd64 only: the Windows server runs under Wine, which is not supported on arm64 here.
  platforms = [
    "linux/amd64"
  ]
}
