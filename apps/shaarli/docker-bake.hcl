target "docker-metadata-action" {}

variable "APP" {
  default = "shaarli"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=shaarli/Shaarli versioning=semver
  default = "0.16.11"
}

// sha256 of shaarli-v${VERSION}-full.zip, taken from the GitHub release asset digest and checked by downloading the asset.
variable "LICENSE" {
  default = "Zlib"
}

variable "SOURCE" {
  default = "https://github.com/shaarli/Shaarli"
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
