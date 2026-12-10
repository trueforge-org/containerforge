target "docker-metadata-action" {}

variable "APP" {
  default = "serpbear"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=towfiqi/serpbear versioning=semver
  default = "3.1.2"
}

variable "SERPBEAR_SHA256" {
  default = "f359a79d7a35a6aae65ae8c1092a7e5da09b5a78edb76948aa8135f652bbd16c"
}

variable "NODE_VERSION" {
  // renovate: datasource=node-version depName=node versioning=semver
  default = "24.22.3"
}

variable "NODE_SHA256_X64" {
  default = "4f2b175a6d53a5c617a80dba2676238a0688cef28c6da4eba35c7d844e66fcfb"
}

variable "NODE_SHA256_ARM64" {
  default = "6e51a2ada00f0011cc266f65d98922b403d7ad88f809ca2aa615a5fe1ce6e86c"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/towfiqi/serpbear"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SERPBEAR_SHA256 = "${SERPBEAR_SHA256}"
    NODE_VERSION = "${NODE_VERSION}"
    NODE_SHA256_X64 = "${NODE_SHA256_X64}"
    NODE_SHA256_ARM64 = "${NODE_SHA256_ARM64}"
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
