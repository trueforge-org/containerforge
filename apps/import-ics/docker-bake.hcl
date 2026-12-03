target "docker-metadata-action" {}

variable "APP" {
  default = "import-ics"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/Vilhjalmr26/import_ics currentValue=main
  default = "ec04d6c113aa9014f2127639db9801a1fb4f9d3b"
}

variable "SUPERCRONIC_VERSION" {
  // renovate: datasource=github-releases depName=aptible/supercronic versioning=semver
  default = "v0.2.52"
}

// sha256 of supercronic-linux-<arch> for SUPERCRONIC_VERSION, computed locally from the
// release assets (upstream publishes no checksum file for this release). Confirm before merge.
variable "SUPERCRONIC_SHA256_AMD64" {
  default = "e618162b8c48b42027460defcfebf68349011c99c65e263a9965623a035be48f"
}

variable "SUPERCRONIC_SHA256_ARM64" {
  default = "24b5a952bd025cb4d49f900b9c68e3d7c525e155296b08457cb9bc6514be2a1d"
}

// UNVERIFIED: upstream publishes no license. NOASSERTION until the maintainer confirms one.
variable "LICENSE" {
  default = "NOASSERTION"
}

variable "SOURCE" {
  default = "https://github.com/Vilhjalmr26/import_ics"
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
