target "docker-metadata-action" {}

variable "APP" {
  default = "serpbear"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=towfiqi/serpbear versioning=semver
  default = "3.1.2"
}

variable "NODE_VERSION" {
  // renovate: datasource=node-version depName=node versioning=semver
  default = "26.15.0"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/towfiqi/serpbear"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    NODE_VERSION = "${NODE_VERSION}"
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
