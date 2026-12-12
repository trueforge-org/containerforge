FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
ARG ARIANG_SHA256

USER root

RUN echo "*** Downloading AriaNg ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends unzip && \
  curl -fsSL -o /tmp/ariang.zip \
    "https://github.com/mayswind/AriaNg/releases/download/${VERSION}/AriaNg-${VERSION}.zip" && \
  echo "${ARIANG_SHA256}  /tmp/ariang.zip" | sha256sum -c - && \
  mkdir -p /tmp/dist && \
  unzip -q /tmp/ariang.zip -d /tmp/dist && \
  rm -f /tmp/ariang.zip && \
  rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

USER root
COPY --from=build --chown=568:568 /tmp/dist/ /usr/share/nginx/html
COPY --from=build /tmp/dist/LICENSE /usr/share/licenses/ariang/LICENSE

COPY --chmod=755 ./ /

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
