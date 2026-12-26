target "docker-metadata-action" {}

variable "APP" {
  default = "rickroll"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/modem7/docker-rickroll currentValue=master
  default = "de86bcc0116a77c67ace47cae1ee9506d667b4dd"
}

variable "LICENSE" {
  // The repo is MIT. The video content licence is not stated upstream, see the PR notes.
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/modem7/docker-rickroll"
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
