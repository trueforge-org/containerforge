target "docker-metadata-action" {}

variable "APP" {
  default = "slskd"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=slskd/slskd versioning=semver
  default = "0.26.2"
}

// sha256 of slskd-${VERSION}-linux-x64.zip, matching the GitHub release asset digest.
variable "SHA256_X64" {
  default = "53102e91e0123f62d17627d5e02a24d9dcd08a165e75182c0f1d76d087510f37"
}

// sha256 of slskd-${VERSION}-linux-arm64.zip, matching the GitHub release asset digest.
variable "SHA256_ARM64" {
  default = "b8acb302df08f7751f2068c779380dec136882adb5af82a081cd0ead8f028a51"
}

variable "LICENSE" {
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/slskd/slskd"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SHA256_X64 = "${SHA256_X64}"
    SHA256_ARM64 = "${SHA256_ARM64}"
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
