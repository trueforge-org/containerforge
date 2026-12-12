target "docker-metadata-action" {}

variable "APP" {
  default = "ariang"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=mayswind/AriaNg versioning=semver
  default = "1.3.15"
}

// sha256 of AriaNg-<VERSION>.zip, computed locally (upstream publishes no checksum). Confirm before merge.
variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/mayswind/AriaNg"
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
