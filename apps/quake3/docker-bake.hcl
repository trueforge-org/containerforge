target "docker-metadata-action" {}

variable "APP" {
  default = "quake3"
}

variable "VERSION" {
  // renovate: datasource=repology depName=ubuntu_26_04/ioquake3 versioning=loose
  default = "1.36"
}

variable "PACKAGE_VERSION" {
  default = "1.36+u20251228.3ef30e75+dfsg-1"
}

variable "LICENSE" {
  default = "GPL-2.0"
}

variable "SOURCE" {
  default = "https://github.com/ioquake/ioq3"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    PACKAGE_VERSION = "${PACKAGE_VERSION}"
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
