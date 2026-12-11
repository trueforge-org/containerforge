target "docker-metadata-action" {}

variable "APP" {
  default = "urban-terror"
}

variable "VERSION" {
  // No renovate annotation: the game has no versioned release feed. 4.3.4 is the latest full release (UrbanTerror434_full.zip).
  default = "4.3.4"
}

variable "SHA256" {
  // sha256 of UrbanTerror434_full.zip from mirror2.urbanterror.info.
  default = "716669cc6c525663b791852e51ff9c94d96f382be39279dab6084dddacb5a4e7"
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
    SHA256 = "${SHA256}"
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
