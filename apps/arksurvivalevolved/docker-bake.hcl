target "docker-metadata-action" {}

variable "APP" {
  default = "arksurvivalevolved"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=arkmanager/ark-server-tools extractVersion=^v(?<version>.+)$
  default = "1.6.69"
}

variable "STEAMCMD_VERSION" {
  // renovate: datasource=deb depName=steamcmd registryUrl=https://archive.ubuntu.com/ubuntu
  default = "20180105-5build1"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/arkmanager/ark-server-tools"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    STEAMCMD_VERSION = "${STEAMCMD_VERSION}"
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
  // The ARK server and SteamCMD binaries are x86 only.
  platforms = [
    "linux/amd64"
  ]
}
