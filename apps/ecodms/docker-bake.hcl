target "docker-metadata-action" {}

variable "APP" {
  default = "ecodms"
}

variable "VERSION" {
  // No renovate datasource: the vendor apt repository (www.ecodms.de/ecodms_<release>/noble) has no
  // GitHub/registry datasource and the path segment changes per release, so bump manually.
  // Keep in sync with the ecodmsserver .deb version and sha256 in the Dockerfile.
  default = "26.01-4"
}

variable "LICENSE" {
  default = "LicenseRef-ecoDMS-Proprietary"
}

variable "SOURCE" {
  default = "https://www.ecodms.de/"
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

// The vendor packages are amd64 only.
target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64"
  ]
}
