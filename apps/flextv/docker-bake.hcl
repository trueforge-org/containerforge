target "docker-metadata-action" {}

variable "APP" {
  default = "flextv"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=d8ahazard/FlexTV packageName=https://github.com/d8ahazard/FlexTV currentDigest=e36245e588c05d6c15a6e6289d44bead2ed89a0f
  // No releases or tags upstream. Pinned to the commit SHA of the master (default) branch.
  default = "e36245e588c05d6c15a6e6289d44bead2ed89a0f"
}

variable "LICENSE" {
  // license.txt is GPL v3 "or (at your option) any later version".
  default = "GPL-3.0-or-later"
}

variable "SOURCE" {
  default = "https://github.com/d8ahazard/FlexTV"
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
