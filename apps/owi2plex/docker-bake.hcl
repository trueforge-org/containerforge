target "docker-metadata-action" {}

variable "APP" {
  default = "owi2plex"
}

variable "VERSION" {
  // renovate: datasource=pypi depName=owi2plex versioning=pep440
  default = "0.1a14"
}

variable "SUPERCRONIC_VERSION" {
  // renovate: datasource=github-releases depName=aptible/supercronic versioning=semver
  default = "v0.2.52"
}

// sha256 of supercronic-linux-<arch> for SUPERCRONIC_VERSION, equal to the digests GitHub reports for the release assets.
variable "SUPERCRONIC_SHA256_AMD64" {
  default = "e618162b8c48b42027460defcfebf68349011c99c65e263a9965623a035be48f"
}

variable "SUPERCRONIC_SHA256_ARM64" {
  default = "24b5a952bd025cb4d49f900b9c68e3d7c525e155296b08457cb9bc6514be2a1d"
}

variable "LICENSE" {
  default = "MPL-2.0"
}

variable "SOURCE" {
  default = "https://github.com/cvarelaruiz/owi2plex"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SUPERCRONIC_VERSION = "${SUPERCRONIC_VERSION}"
    SUPERCRONIC_SHA256_AMD64 = "${SUPERCRONIC_SHA256_AMD64}"
    SUPERCRONIC_SHA256_ARM64 = "${SUPERCRONIC_SHA256_ARM64}"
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
