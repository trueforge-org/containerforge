target "docker-metadata-action" {}

variable "APP" {
  default = "jenkins"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=jenkinsci/jenkins versioning=loose
  default = "2.544"
}

// Not managed by renovate: update together with VERSION, from get.jenkins.io/war/<version>/jenkins.war.sha256
variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/jenkinsci/jenkins"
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
