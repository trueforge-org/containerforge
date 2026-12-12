target "docker-metadata-action" {}

variable "APP" {
  default = "guacamole"
}

variable "VERSION" {
  // renovate: datasource=docker depName=guacamole/guacamole versioning=semver
  default = "1.6.0"
}

variable "TOMCAT_VERSION" {
  // renovate: datasource=maven depName=org.apache.tomcat:tomcat versioning=semver
  default = "9.0.124"
}

// UNVERIFIED: Apache-2.0 is expected for apache/guacamole-client. Confirm from the LICENSE file.
variable "LICENSE" {
  default = "Apache-2.0"
}

variable "SOURCE" {
  default = "https://github.com/apache/guacamole-client"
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
