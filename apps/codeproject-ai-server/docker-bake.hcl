target "docker-metadata-action" {}

variable "APP" {
  default = "codeproject-ai-server"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=codeproject/CodeProject.AI-Server versioning=loose
  // Tags are v-prefixed; the Dockerfile strips the v. 2.9.5 is used because it has both x64 and arm64 installers.
  default = "2.9.5"
}

variable "CPAI_SHA256_AMD64" {
  // sha256 of codeproject.ai-server_2.9.5_Ubuntu_x64.zip (28664456 bytes), computed from the CDN download. No checksum is published upstream.
  default = "68f1c57c1a372524ef030bad68e3235697b32b7d6ae3b7a9dff9387a342f7d25"
}

variable "CPAI_SHA256_ARM64" {
  // sha256 of codeproject.ai-server_2.9.5_Ubuntu_arm64.zip (26154732 bytes), computed from the CDN download. No checksum is published upstream.
  default = "df4bdb11ca900d6263c11c9eff7c442061b3467b9df17012b49eb7460f525cd7"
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
    CPAI_SHA256_AMD64 = "${CPAI_SHA256_AMD64}"
    CPAI_SHA256_ARM64 = "${CPAI_SHA256_ARM64}"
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
