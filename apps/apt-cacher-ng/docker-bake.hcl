target "docker-metadata-action" {}

variable "APP" {
  default = "apt-cacher-ng"
}

variable "VERSION" {
  // The upstream part of PACKAGE_VERSION, without the apt epoch and revision
  default = regex_replace(PACKAGE_VERSION, "^([0-9]+:)?([0-9.]+).*$", "$2")
}

variable "PACKAGE_VERSION" {
  // renovate: datasource=deb depName=apt-cacher-ng versioning=deb
  default = "3.7.5-1.1"
}

variable "LICENSE" {
  // UNVERIFIED: confirm from /usr/share/doc/apt-cacher-ng/copyright once the package is installed.
  default = "GPL-2.0-or-later"
}

variable "SOURCE" {
  default = "https://www.unix-ag.uni-kl.de/~bloch/acng/"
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
