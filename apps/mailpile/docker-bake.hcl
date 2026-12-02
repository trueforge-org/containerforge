target "docker-metadata-action" {}

variable "APP" {
  default = "mailpile"
}

variable "VERSION" {
  // renovate: datasource=github-tags depName=mailpile/Mailpile versioning=loose
  default = "1.0.0rc6"
}

// sha256 of the GitHub tag archive for VERSION. Upstream publishes no checksum, so this is computed from the archive.
variable "MAILPILE_SHA256" {
  default = "db4ee7d43b049fe8ffbd99225e9be7c9d66258bb7d30636c3361de1f2a08e0e0"
}

// UNVERIFIED: AGPLv3 per the upstream repo (COPYING.md); confirm -only or -or-later.
variable "LICENSE" {
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/mailpile/Mailpile"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    MAILPILE_SHA256 = "${MAILPILE_SHA256}"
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
