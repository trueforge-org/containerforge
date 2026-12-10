target "docker-metadata-action" {}

variable "APP" {
  default = "notarius"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=agusalex/Notarius versioning=loose
  default = "1.1-2"
}

variable "TOMCAT_VERSION" {
  // renovate: datasource=maven depName=org.apache.tomcat:tomcat versioning=loose
  default = "9.0.124"
}

variable "LICENSE" {
  default = "GPL-3.0"
}

variable "SOURCE" {
  default = "https://github.com/agusalex/Notarius"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    TOMCAT_VERSION = "${TOMCAT_VERSION}"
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
