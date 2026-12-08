target "docker-metadata-action" {}

variable "APP" {
  default = "calendarr"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=jordanlambrecht/calendarr versioning=semver
  // UNVERIFIED: renovate may need a tag-prefix setting for the "v" tags
  default = "1.5.2"
}

// sha256 of calendarr-<VERSION>.tar.gz (GitHub tag archive), computed locally (upstream publishes no checksum). Confirm before merge.
variable "CALENDARR_SHA256" {
  default = "46e1b5023e49ccc6f085f482fd2083b2d31cb262a163d5acba8cb5fd1de62a14"
}

variable "LICENSE" {
  default = "GPL-3.0"
}

variable "SOURCE" {
  default = "https://github.com/jordanlambrecht/calendarr"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    CALENDARR_SHA256 = "${CALENDARR_SHA256}"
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
