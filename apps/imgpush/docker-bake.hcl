target "docker-metadata-action" {}

variable "APP" {
  default = "imgpush"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/hauxir/imgpush currentValue=master
  default = "c561fdaf68de71b24785eaaaa887e8eac7f81e44"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/hauxir/imgpush"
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
