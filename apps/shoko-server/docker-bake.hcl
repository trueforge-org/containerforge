target "docker-metadata-action" {}

variable "APP" {
  default = "shoko-server"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=ShokoAnime/ShokoServer versioning=semver
  default = "5.3.3"
}

variable "WEBUI_VERSION" {
  // renovate: datasource=github-releases depName=ShokoAnime/Shoko-WebUI versioning=semver
  default = "2.6.0"
}

variable "WEBUI_URL" {
  default = "https://github.com/ShokoAnime/Shoko-WebUI/releases/download/v${WEBUI_VERSION}/Shoko-WebUI-v${WEBUI_VERSION}.zip"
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
    WEBUI_URL = "${WEBUI_URL}"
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
