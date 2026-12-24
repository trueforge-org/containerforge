target "docker-metadata-action" {}

variable "APP" {
  default = "sinusbot"
}

variable "VERSION" {
  // No Renovate lookup: upstream publishes no version list.
  default = "1.1h"
}

variable "YTDLP_VERSION" {
  // renovate: datasource=github-releases depName=yt-dlp/yt-dlp versioning=loose
  default = "2026.12.12"
}

variable "DENO_VERSION" {
  // renovate: datasource=github-releases depName=denoland/deno versioning=semver
  default = "2.9.10"
}

variable "LICENSE" {
  // UNVERIFIED: closed-source vendor licence. Linux use needs a TeamSpeak licence or a hosting provider.
  default = "UNVERIFIED"
}

variable "SOURCE" {
  default = "https://github.com/gamer92000/sinusbot-docker"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    YTDLP_VERSION = "${YTDLP_VERSION}"
    DENO_VERSION = "${DENO_VERSION}"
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

// amd64 only: the vendor binary has no arm64 build. The Dockerfile refuses other arches.
target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64"
  ]
}
