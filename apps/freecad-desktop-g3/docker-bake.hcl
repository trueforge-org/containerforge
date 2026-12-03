target "docker-metadata-action" {}

variable "APP" {
  default = "freecad-desktop-g3"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=FreeCAD/FreeCAD versioning=loose
  default = "1.1.4"
}

// sha256 of the AppImage files of VERSION, from the FreeCAD_<VERSION>-Linux-<arch>-py311.AppImage-SHA256.txt files published with the release. Update together with VERSION.
variable "FREECAD_SHA256_AMD64" {
  default = "f6dc6ba676e5ac96a565ebc8d657232f94c6158e85b4352141bd1a46f6b43434"
}

variable "FREECAD_SHA256_ARM64" {
  default = "675d1a4295b2183e0e1d816a4b5557dcb63aeced4e60aaa28d6c3686f4c71dc9"
}

// UNVERIFIED: FreeCAD is documented as LGPL-2.0-or-later; confirm from the release.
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
    FREECAD_SHA256_AMD64 = "${FREECAD_SHA256_AMD64}"
    FREECAD_SHA256_ARM64 = "${FREECAD_SHA256_ARM64}"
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
