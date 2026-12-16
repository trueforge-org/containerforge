target "docker-metadata-action" {}

variable "APP" {
  default = "colonysurvival"
}

variable "VERSION" {
  // renovate: datasource=docker depName=ghcr.io/trueforge-org/steamcmd versioning=loose
  // This is the published apps/steamcmd base tag (20180105-5build1 is not in the registry).
  default = "20180105.0.0"
}

// UNVERIFIED: the license of the packaging and of the Steam-licensed game is not decided yet.
variable "LICENSE" {
  default = "UNVERIFIED"
}

variable "SOURCE" {
  default = "https://store.steampowered.com/app/748090/"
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

// arm64 is not supported: the SteamCMD bootstrap is 32-bit x86.
target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64"
  ]
}
