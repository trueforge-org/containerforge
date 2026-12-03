target "docker-metadata-action" {}

variable "APP" {
  default = "mininote"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/muety/mininote currentValue=master
  // UNVERIFIED: short commit SHA from the plan; replace with the full 40-character SHA once resolved
  default = "e9d24b5"
}

variable "COREPACK_VERSION" {
  // renovate: datasource=npm depName=corepack
  default = "0.36.0"
}

// Yarn berry version for the root and webapp projects. Pinned so both use the same version; "stable" resolved 4.19.0 at root and 4.5.3 in webapp, and 4.5.3 rejects the approvedGitRepositories key in .yarnrc.yml.
variable "YARN_VERSION" {
  // renovate: datasource=npm depName=@yarnpkg/cli-dist
  default = "4.19.0"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/muety/mininote"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    COREPACK_VERSION = "${COREPACK_VERSION}"
    YARN_VERSION = "${YARN_VERSION}"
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
