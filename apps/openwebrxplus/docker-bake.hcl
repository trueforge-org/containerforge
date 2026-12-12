target "docker-metadata-action" {}

variable "APP" {
  default = "openwebrxplus"
}

variable "VERSION" {
  // Must match owrx/version.py of the pinned OPENWEBRX_COMMIT in the Dockerfile (checked at build time).
  // renovate: datasource=docker depName=slechev/openwebrxplus-softmbe versioning=loose
  default = "1.2.133"
}

variable "LICENSE" {
  // luarvique/openwebrx is AGPL-3.0 (LICENSE.txt, GAGPL in setup.py).
  default = "AGPL-3.0-only"
}

variable "SOURCE" {
  default = "https://github.com/luarvique/openwebrx"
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
