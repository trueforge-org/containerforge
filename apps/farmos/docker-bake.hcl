target "docker-metadata-action" {}

variable "APP" {
  default = "farmos"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=farmOS/farmOS versioning=semver
  default = "4.1.1"
}

// UNVERIFIED: plain GPL-2.0 as reported by GitHub. Confirm -only or -or-later against the LICENSE.txt header.
variable "LICENSE" {
  default = "GPL-2.0"
}

variable "SOURCE" {
  default = "https://github.com/farmOS/farmOS"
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
