target "docker-metadata-action" {}

variable "APP" {
  default = "shoko-server"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=ShokoAnime/ShokoServer versioning=semver
  default = "5.3.3"
}

variable "SHOKO_SHA256" {
  // UNVERIFIED: no checksum is published with the release; pinned from the first download of Shoko.CLI_Framework_any-x64.zip.
  default = "68d18355af1837753f03fac5e97ac467f1800e5c31d62b6a0ec656ae83a0060d"
}

variable "WEBUI_VERSION" {
  // renovate: datasource=github-releases depName=ShokoAnime/Shoko-WebUI versioning=semver
  default = "2.6.0"
}

variable "WEBUI_URL" {
  default = "https://github.com/ShokoAnime/Shoko-WebUI/releases/download/v${WEBUI_VERSION}/Shoko-WebUI-v${WEBUI_VERSION}.zip"
}

variable "WEBUI_SHA256" {
  // sha256 of Shoko-WebUI-v2.6.0.zip, matches the GitHub release asset digest.
  default = "e9c88076ef6f9b74e495a1556d0f863f4e067d1d940fbbf76a6b63cdb6285939"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/ShokoAnime/ShokoServer"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SHOKO_SHA256 = "${SHOKO_SHA256}"
    WEBUI_URL = "${WEBUI_URL}"
    WEBUI_SHA256 = "${WEBUI_SHA256}"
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
  // amd64 only until an arm64 build is validated (plan section 4 and 5).
  platforms = [
    "linux/amd64"
  ]
}
