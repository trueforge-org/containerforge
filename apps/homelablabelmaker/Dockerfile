FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS builder

ARG VERSION
USER root
WORKDIR /tmp/src

# Static site from a pinned commit (upstream has no releases or tags).
RUN set -eux; \
    curl -fsSL -o /tmp/src.tar.gz "https://github.com/DavidSpek/homelablabelmaker/archive/${VERSION}.tar.gz"; \
    tar xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    rm /tmp/src.tar.gz; \
    test -f index.html; \
    mkdir -p /tmp/site; \
    cp -r index.html css fonts img js v1 reddit_snoo.png /tmp/site/

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

ARG VERSION
USER root

# Upstream ships no license file. Record provenance instead of inventing a license.
RUN set -eux; \
    mkdir -p /usr/share/licenses/homelablabelmaker; \
    printf '%s\n' \
      "Source: https://github.com/DavidSpek/homelablabelmaker" \
      "Commit: ${VERSION}" \
      "No license file is provided by the upstream repository." \
      > /usr/share/licenses/homelablabelmaker/NOTICE

COPY --from=builder --chown=568:568 /tmp/site/ /usr/share/nginx/html/

# Copy configuration files into container
COPY --chmod=755 ./ /

USER apps
COPY --chmod=0755 . /

WORKDIR /usr/share/nginx/html

VOLUME /config
