target "docker-metadata-action" {}

variable "APP" {
  default = "quake3"
}

variable "VERSION" {
  // The upstream part of PACKAGE_VERSION, without the apt epoch and revision
  default = regex_replace(PACKAGE_VERSION, "^([0-9]+:)?([0-9.]+).*$", "$2")
}

variable "PACKAGE_VERSION" {
  // renovate: datasource=deb depName=ioquake3 versioning=deb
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
