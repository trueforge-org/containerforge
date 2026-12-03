target "docker-metadata-action" {}

variable "APP" {
  default = "shlink"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=shlinkio/shlink versioning=semver
  default = "5.1.9"
}

variable "SHLINK_SHA256" {
  // UNVERIFIED: no upstream checksum published; pinned trust-on-first-use from the v5.1.9 zip download
  default = "097cc3384fef4d92b3ee4c0628e1e3e645becbfb96d630eff20c57c7ca096776"
}

variable "RR_VERSION" {
  // renovate: datasource=github-releases depName=roadrunner-server/roadrunner versioning=semver
  default = "3.0.1"
}

variable "RR_SHA256_AMD64" {
  // UNVERIFIED: no checksums file published; pinned from the GitHub release asset digest (v3.0.1)
  default = "a6156d34a08cfdfba4934e737ed3208b11c6eab666def5c81f1b640ef43568e7"
}

variable "RR_SHA256_ARM64" {
  // UNVERIFIED: no checksums file published; pinned from the GitHub release asset digest (v3.0.1)
  default = "c07f8556080b8c995c82ecc5cdf13c60c18d01da966eede848f657810b17dbd3"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/shlinkio/shlink"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SHLINK_SHA256 = "${SHLINK_SHA256}"
    RR_VERSION = "${RR_VERSION}"
    RR_SHA256_AMD64 = "${RR_SHA256_AMD64}"
    RR_SHA256_ARM64 = "${RR_SHA256_ARM64}"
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
