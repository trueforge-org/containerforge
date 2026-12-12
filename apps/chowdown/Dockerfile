# Builder: upstream gh-pages is Jekyll source, not a built static site, so it is built here.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS builder

ARG VERSION
USER root
ENV HOME=/tmp
WORKDIR /tmp/src

RUN echo "*** Installing Jekyll ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends jekyll && \
  rm -rf /var/lib/apt/lists/*

# No upstream checksum exists; the full commit SHA in the URL is the integrity control.
RUN echo "*** Building chowdown ${VERSION} ***" && \
  curl -fsSL -o /tmp/chowdown.tar.gz "https://github.com/clarklab/chowdown/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/chowdown.tar.gz -C /tmp/src --strip-components=1 && \
  rm -f /tmp/chowdown.tar.gz && \
  jekyll build --source /tmp/src --destination /tmp/site --baseurl "" --disable-disk-cache && \
  test -f /tmp/site/index.html && \
  (grep -rl 'https://chowdown.io' /tmp/site || true)

# Runtime: the ContainerForge nginx base serves /usr/share/nginx/html and seeds /config.
FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

USER root

COPY --from=builder --chown=568:568 /tmp/site/ /usr/share/nginx/html/

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
