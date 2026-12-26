target "docker-metadata-action" {}

variable "APP" {
  default = "obs-ndi"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=DistroAV/DistroAV versioning=loose
  default = "6.2.2"
}

variable "OBS_VERSION" {
  // The upstream part of OBS_PACKAGE_VERSION, without the apt epoch and revision
  default = regex_replace(OBS_PACKAGE_VERSION, "^([0-9]+:)?([0-9.]+).*$", "$2")
}

variable "OBS_PACKAGE_VERSION" {
  // renovate: datasource=deb depName=obs-studio versioning=deb
  default = "32.1.0-0ubuntu3"
}

variable "LICENSE" {
  default = "GPL-2.0-only"
}

variable "SOURCE" {
  default = "https://github.com/DistroAV/DistroAV"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    OBS_VERSION = "${OBS_VERSION}"
    OBS_PACKAGE_VERSION = "${OBS_PACKAGE_VERSION}"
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
  // DistroAV publishes no arm64 Linux build, so this image is amd64 only
  platforms = [
    "linux/amd64"
  ]
}
