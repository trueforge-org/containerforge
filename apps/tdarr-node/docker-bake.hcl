target "docker-metadata-action" {}

variable "APP" {
  default = "tdarr-node"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=HaveAGitGat/Tdarr versioning=loose
  default = "3.11.00"
}

variable "LICENSE" {
  // Tdarr is distributed under its own EULA (LICENSE.md in the repository), which has no SPDX id.
  default = "LicenseRef-Tdarr-EULA"
}

variable "SOURCE" {
  default = "https://github.com/HaveAGitGat/Tdarr"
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
