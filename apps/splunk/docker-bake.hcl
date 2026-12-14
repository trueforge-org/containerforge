target "docker-metadata-action" {}

variable "APP" {
  default = "splunk"
}

variable "VERSION" {
  // renovate: datasource=docker depName=splunk/splunk
  default = "10.6.2"
}

// Bump together with VERSION by hand: the build id is not derivable from the tag.
variable "SPLUNK_BUILD" {
  default = "10.6.2.5-b07ce3b48d58"
}

// From the .sha512 file published next to the tarball (splunk-10.6.2.5-b07ce3b48d58-linux-amd64.tgz.sha512). Bump together with VERSION.
// Proprietary Splunk General Terms. Redistribution in a public image is not confirmed (see drafts plan).
variable "LICENSE" {
  default = "LicenseRef-Splunk-General-Terms"
}

variable "SOURCE" {
  default = "https://www.splunk.com/en_us/download/splunk-enterprise.html"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    SPLUNK_BUILD = "${SPLUNK_BUILD}"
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

// Splunk publishes no arm64 Linux build.
target "image-all" {
  inherits = ["image"]
  platforms = [
    "linux/amd64"
  ]
}
