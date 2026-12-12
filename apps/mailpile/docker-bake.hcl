target "docker-metadata-action" {}

variable "APP" {
  default = "mailpile"
}

variable "VERSION" {
  // renovate: datasource=github-tags depName=mailpile/Mailpile versioning=loose
  default = "1.0.0rc6"
}

// sha256 of the GitHub tag archive for VERSION. Upstream publishes no checksum, so this is computed from the archive.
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
