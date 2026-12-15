target "docker-metadata-action" {}

variable "APP" {
  default = "urban-terror"
}

variable "VERSION" {
  // No renovate annotation: the game has no versioned release feed. 4.3.4 is the latest full release (UrbanTerror434_full.zip).
  default = "4.3.4"
}

variable "LICENSE" {
  // Proprietary freeware game data (FrozenSand Urban Terror license).
  default = "LicenseRef-UrbanTerror-Freeware"
}

variable "SOURCE" {
  default = "https://www.urbanterror.info/home/"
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
  // arm64 is not built: the server binary is x86_64 only, and the ioq3 compile is unvalidated.
  platforms = [
    "linux/amd64"
  ]
}
