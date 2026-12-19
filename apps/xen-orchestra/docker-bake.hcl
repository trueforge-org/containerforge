target "docker-metadata-action" {}

variable "APP" {
  default = "xen-orchestra"
}

variable "VERSION" {
  // renovate: datasource=docker depName=ronivay/xen-orchestra versioning=loose
  default = "5.217.0"
}

// Commit of vatesfr/xen-orchestra that matches VERSION. 8ff7d4e1 is the commit that sets packages/xo-server to 5.215.0.
// Renovate does not bump this. Update it by hand with VERSION.
variable "XO_REF" {
  default = "8ff7d4e190ca07a96aa4409615c66a9cd96e935b"
}

// UNVERIFIED: copied from apps/valkey, not checked against ubuntu 26.04 for this image.
variable "VALKEY_PACKAGE_VERSION" {
  default = "9.0.4-0ubuntu0.2"
}

variable "LICENSE" {
  default = "AGPL-3.0-or-later"
}

variable "SOURCE" {
  default = "https://github.com/vatesfr/xen-orchestra/"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    XO_REF = "${XO_REF}"
    VALKEY_PACKAGE_VERSION = "${VALKEY_PACKAGE_VERSION}"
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
