target "docker-metadata-action" {}

variable "APP" {
  default = "twtxt"
}

variable "VERSION" {
  // renovate: datasource=git-tags depName=https://git.mills.io/yarnsocial/yarn versioning=loose
  default = "0.16.0"
}

// sha256 of the source tarball for VERSION.
variable "CHECKSUM" {
  default = "60dcdfe96090235c77d4627081bc3e5e2590ce65bcaa55155b91862605a8573f"
}

variable "LICENSE" {
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://git.mills.io/yarnsocial/yarn"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    CHECKSUM = "${CHECKSUM}"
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
