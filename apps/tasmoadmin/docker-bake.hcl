target "docker-metadata-action" {}

variable "APP" {
  default = "tasmoadmin"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=TasmoAdmin/TasmoAdmin versioning=semver
  default = "5.1.2"
}

// sha256 of tasmoadmin_v${VERSION}.tar.gz. Upstream publishes no checksum file; this digest is the one GitHub reports for the release asset and was checked against a local download. Update it with VERSION.
variable "TASMOADMIN_SHA256" {
  default = "41307d9a8dd760a3c91492e72d886d30aa8264ef79e983f1010082853dca873a"
}

variable "LICENSE" {
  default = "GPL-3.0"
}

variable "SOURCE" {
  default = "https://github.com/TasmoAdmin/TasmoAdmin"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    TASMOADMIN_SHA256 = "${TASMOADMIN_SHA256}"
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
