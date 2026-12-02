target "docker-metadata-action" {}

variable "APP" {
  default = "h5ai"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=lrsjng/h5ai versioning=loose
  default = "0.30.0"
}

// Manually maintained: sha256 of h5ai-${VERSION}.zip. Renovate cannot update it.
// Computed from the v0.30.0 release asset (h5ai-0.30.0.zip).
variable "H5AI_SHA256" {
  default = "fe138305a61d72094beb8c507dab728020158e4b00dae695a60b9803babb3e30"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/lrsjng/h5ai"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    H5AI_SHA256 = "${H5AI_SHA256}"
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
