target "docker-metadata-action" {}

variable "APP" {
  default = "lancache-monolithic"
}

variable "VERSION" {
  // renovate: datasource=git-refs depName=https://github.com/lancachenet/monolithic currentValue=master
  // Upstream publishes no releases or tags, so this is the commit the nginx config is built from.
  default = "a68ad4bf07e2ea0c41c181df8cac2ab1bf41f404"
}

variable "CACHE_DOMAINS_REF" {
  // renovate: datasource=git-refs depName=https://github.com/uklans/cache-domains currentValue=master
  default = "f7d6206f4769d6bf0274b5ad79e6bebda7753b17"
}

variable "LICENSE" {
  default = "MIT"
}

variable "SOURCE" {
  default = "https://github.com/lancachenet/monolithic"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
    CACHE_DOMAINS_REF = "${CACHE_DOMAINS_REF}"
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
