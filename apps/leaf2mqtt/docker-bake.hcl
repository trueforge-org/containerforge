target "docker-metadata-action" {}

variable "APP" {
  default = "leaf2mqtt"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=mitsumaui/leaf2mqtt versioning=loose
  // UNVERIFIED: renovate will not bump an archived repository, which is expected.
  default = "v0.6"
}

// Dart 2.x SDK version (pubspec needs sdk <3.0.0, Dart 2.19.6 is the last 2.x release). No renovate tracking.
variable "DART_SDK_VERSION" {
  default = "2.19.6"
}

// sha256 of dartsdk-linux-x64-release.zip for DART_SDK_VERSION, from the Dart archive .sha256sum file.
variable "DART_SDK_SHA256_AMD64" {
  default = "0fdff25e6acba3d6094155a7e341634f8de3477e86c2fda4ad47232c1adf704f"
}

// sha256 of dartsdk-linux-arm64-release.zip for DART_SDK_VERSION, from the Dart archive .sha256sum file.
variable "DART_SDK_SHA256_ARM64" {
  default = "6913b7c0b3b78bc141d372cd473da21771e57372b1ab45c977ce1550c8ff0b9c"
}

// sha256 of the v0.6 source tarball (GitHub archive for tag v0.6).
variable "LEAF2MQTT_SHA256" {
  default = "7b013485c4e63f1348ca593117e7efd9a95784e6595e8876a6649d62fd638965"
}

variable "LICENSE" {
  default = "GPL-3.0"
}

variable "SOURCE" {
  default = "https://github.com/mitsumaui/leaf2mqtt"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    DART_SDK_VERSION = "${DART_SDK_VERSION}"
    DART_SDK_SHA256_AMD64 = "${DART_SDK_SHA256_AMD64}"
    DART_SDK_SHA256_ARM64 = "${DART_SDK_SHA256_ARM64}"
    LEAF2MQTT_SHA256 = "${LEAF2MQTT_SHA256}"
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
