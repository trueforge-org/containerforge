target "docker-metadata-action" {}

variable "APP" {
  default = "shaarli"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=shaarli/Shaarli versioning=semver
  default = "0.16.11"
}

// sha256 of shaarli-v${VERSION}-full.zip, taken from the GitHub release asset digest and checked by downloading the asset.
variable "SHAARLI_SHA256" {
  default = "f60affb376e69ddb33679a1b75604e2c0965cc795f89295a9a8aaa3ba5d9c5e8"
}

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
    SHAARLI_SHA256 = "${SHAARLI_SHA256}"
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
