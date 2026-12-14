target "docker-metadata-action" {}

variable "APP" {
  default = "factorioservermanager"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=OpenFactorioServerManager/factorio-server-manager versioning=semver
  default = "0.10.1"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/OpenFactorioServerManager/factorio-server-manager"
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
  // amd64 only: the FSM binary and Factorio headless have no arm64 build.
  platforms = [
    "linux/amd64"
  ]
}
