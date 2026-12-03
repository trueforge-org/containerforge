target "docker-metadata-action" {}

variable "APP" {
  default = "fabulinus"
}

variable "VERSION" {
  // renovate: datasource=docker depName=tytn/fabulinus versioning=loose
  default = "latest-cpu"
}

variable "LICENSE" {
  default = "LicenseRef-TitanML-Takeoff-Community"
}

variable "SOURCE" {
  default = "https://github.com/titanml/takeoff-community"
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
  # upstream only publishes linux/amd64
  platforms = [
    "linux/amd64"
  ]
}
