target "docker-metadata-action" {}

variable "APP" {
  default = "codeproject-ai-server"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=codeproject/CodeProject.AI-Server versioning=loose
  // Tags are v-prefixed; the Dockerfile strips the v. 2.9.5 is used because it has both x64 and arm64 installers.
  default = "2.9.5"
}

variable "LICENSE" {
  // SSPL-1.0 is not an OSI license. Call it out in the PR.
  default = "SSPL-1.0"
}

variable "SOURCE" {
  default = "https://github.com/codeproject/CodeProject.AI-Server"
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
