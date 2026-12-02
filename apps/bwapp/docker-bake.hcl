target "docker-metadata-action" {}

variable "APP" {
  default = "bwapp"
}

variable "VERSION" {
  // no renovate datasource: SourceForge is not supported and the project is archived. Pin manually.
  default = "2.2"
}

variable "BWAPP_SHA256" {
  // sha256 of bWAPPv2.2.zip (15053995 bytes), computed from the SourceForge download (SourceForge publishes none)
  default = "7302d76b37f70e58894605707160c9d0376ad5ac8c51e893a9abdb85f561f18c"
}

variable "LICENSE" {
  default = "CC-BY-NC-ND-4.0"
}

variable "SOURCE" {
  default = "https://www.itsecgames.com/"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    BWAPP_SHA256 = "${BWAPP_SHA256}"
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
