target "docker-metadata-action" {}

variable "APP" {
  default = "onlyoffice-document-server"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=ONLYOFFICE/DocumentServer versioning=semver extractVersion=^v(?<version>.+)$
  default = "10.0.0"
}

variable "ONLYOFFICE_SHA256_AMD64" {
  // sha256 of onlyoffice-documentserver_amd64.deb for VERSION 10.0.0 (verified against the release asset)
  default = "c841776e56f4987d38516f5718d7b87b89263436178a03a4bee29fd748a11c20"
}

variable "ONLYOFFICE_SHA256_ARM64" {
  // sha256 of onlyoffice-documentserver_arm64.deb for VERSION 10.0.0 (verified against the release asset)
  default = "ea27422f3f4749cead8dce7a738eb1f6950b0c42d441ba930f338eeb40f34a9f"
}

variable "LICENSE" {
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/ONLYOFFICE/DocumentServer"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    ONLYOFFICE_SHA256_AMD64 = "${ONLYOFFICE_SHA256_AMD64}"
    ONLYOFFICE_SHA256_ARM64 = "${ONLYOFFICE_SHA256_ARM64}"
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
