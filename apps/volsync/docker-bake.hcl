target "docker-metadata-action" {}

variable "APP" {
  default = "volsync"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=backube/volsync versioning=semver
  default = "v0.17.0"
}

variable "RCLONE_VERSION" {
  // renovate: datasource=github-tags depName=rclone/rclone versioning=semver
  default = "v1.76.1"
}

variable "SYNCTHING_VERSION" {
  // renovate: datasource=github-releases depName=syncthing/syncthing versioning=semver
  default = "v1.30.0"
}

variable "DISKRSYNC_VERSION" {
  // renovate: datasource=github-tags depName=dop251/diskrsync versioning=semver
  default = "v1.3.0"
}

variable "LICENSE" {
  default = "AGPL-3.0"
}

variable "SOURCE" {
  default = "https://github.com/backube/volsync"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    RCLONE_VERSION = "${RCLONE_VERSION}"
    SYNCTHING_VERSION = "${SYNCTHING_VERSION}"
    DISKRSYNC_VERSION = "${DISKRSYNC_VERSION}"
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
