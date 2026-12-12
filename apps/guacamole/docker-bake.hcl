target "docker-metadata-action" {}

variable "APP" {
  default = "guacamole"
}

variable "VERSION" {
  // renovate: datasource=docker depName=guacamole/guacamole versioning=semver
  default = "1.6.0"
}

// sha256 of guacamole-${VERSION}.war from https://dlcdn.apache.org/guacamole/1.6.0/binary/guacamole-1.6.0.war.sha256
// Bump together with VERSION.
variable "GUACAMOLE_SHA256" {
  default = "b41ceb1e2df010b54db563e0b00edb8d5fe9f073c6168462e4c978df0fc6e716"
}

variable "TOMCAT_VERSION" {
  // renovate: datasource=maven depName=org.apache.tomcat:tomcat versioning=semver
  default = "11.0.30"
}

// sha512 of apache-tomcat-${TOMCAT_VERSION}.tar.gz from https://downloads.apache.org/tomcat/tomcat-9/v9.0.124/bin/apache-tomcat-9.0.124.tar.gz.sha512
// Bump together with TOMCAT_VERSION.
variable "TOMCAT_SHA512" {
  default = "925e4fefe25b2ecccd032acd0b4cb1b506455037ed0f8b0e51824bed839c5e92bf5e58982b990d2fdcbc790bcda1a533db7faffb325f8a7baee939fc8ae871c1"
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
    GUACAMOLE_SHA256 = "${GUACAMOLE_SHA256}"
    TOMCAT_VERSION = "${TOMCAT_VERSION}"
    TOMCAT_SHA512 = "${TOMCAT_SHA512}"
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
