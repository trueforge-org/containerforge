target "docker-metadata-action" {}

variable "APP" {
  default = "llalon-github-backup"
}

variable "VERSION" {
  // Wrapper version. Upstream has no releases; bump with GITHUB_BACKUP_REF.
  default = "0.1.0"
}

variable "GITHUB_BACKUP_REF" {
  // renovate: datasource=git-refs depName=https://github.com/abusesa/github-backup currentValue=master
  default = "1edd06c0425a1061813f742479b21d7367a371ed"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/abusesa/github-backup"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    GITHUB_BACKUP_REF = "${GITHUB_BACKUP_REF}"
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
