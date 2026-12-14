target "docker-metadata-action" {}

variable "APP" {
  default = "freecad-desktop-g3"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=FreeCAD/FreeCAD versioning=loose
  default = "1.1.4"
}

// sha256 of the AppImage files of VERSION, from the FreeCAD_<VERSION>-Linux-<arch>-py311.AppImage-SHA256.txt files published with the release. Update together with VERSION.
variable "LICENSE" {
  default = "LGPL-2.1-or-later"
}

variable "SOURCE" {
  default = "https://github.com/FreeCAD/FreeCAD"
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
