target "docker-metadata-action" {}

variable "APP" {
  default = "shorturl"
}

variable "VERSION" {
  // renovate: datasource=git-tags depName=https://git.mills.io/prologic/shorturl versioning=semver
  // UNVERIFIED: Renovate may not read this Gitea host; if not, bump manually.
  default = "v0.1.0"
}

variable "CHECKSUM" {
  // sha256 of https://git.mills.io/prologic/shorturl/archive/v0.1.0.tar.gz (computed from the archive, which is stable across downloads).
  default = "8d45eb2f4242ed7088a1b7d5685e4abb9be1a620a027aa2e54cdd1b2e2cbd296"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://git.mills.io/prologic/shorturl"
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
