# UNVERIFIED throughout: upstream builds on ruby:4.0.10-alpine. Ubuntu packages for ruby, nodejs, yarnpkg,
# libonnxruntime and the pdfium library, plus the pdfium musl-vs-glibc question, must be checked on the first build.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS download

ARG TARGETARCH
USER root

RUN echo "*** Downloading fonts, model and pdfium ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends ca-certificates curl && \
  rm -rf /var/lib/apt/lists/* && \
  mkdir -p /out/fonts /out/licenses && \
  curl -fsSL -o /out/fonts/GoNotoKurrent-Regular.ttf "https://github.com/satbyy/go-noto-universal/releases/download/v7.0/GoNotoKurrent-Regular.ttf" && \
  curl -fsSL -o /out/fonts/GoNotoKurrent-Bold.ttf "https://github.com/satbyy/go-noto-universal/releases/download/v7.0/GoNotoKurrent-Bold.ttf" && \
  curl -fsSL -o /out/fonts/DancingScript-Regular.otf "https://github.com/impallari/DancingScript/raw/master/fonts/DancingScript-Regular.otf" && \
  curl -fsSL -o /out/licenses/DancingScript-OFL.txt "https://raw.githubusercontent.com/impallari/DancingScript/master/OFL.txt" && \
  curl -fsSL -o /out/licenses/noto-fonts-LICENSE.txt "https://raw.githubusercontent.com/notofonts/noto-fonts/refs/heads/main/LICENSE" && \
  curl -fsSL -o /out/model.onnx "https://github.com/docusealco/fields-detection/releases/download/2.0.0/model_704_int8.onnx"

# Upstream pins the docusealco/pdfium-binaries fork, which exports FPDF_HasOnlyDSSChanges (needed by lib/pdfium.rb) but only ships musl builds.
# The musl library links libc.so and imports atexit, so it is repointed to glibc (libc.so.6) and given a tiny shim that provides atexit.
RUN echo "*** Installing pdfium ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends gcc libc6-dev patchelf unzip && \
  rm -rf /var/lib/apt/lists/* && \
  case "${TARGETARCH}" in \
    amd64) PDFIUM_ARCH=x86_64; PDFIUM_SHA256=bbca8a648dbd1ba81f9c6c223f21dc394cf1ad381c6c17d60c6dcc4a7d3a2ae0 ;; \
    arm64) PDFIUM_ARCH=aarch64; PDFIUM_SHA256=73b72ed79b9bfdd494dee7e863482c24971a8d4b11f6cd1289aa170d31304a1f ;; \
    *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/pdfium.zip "https://github.com/docusealco/pdfium-binaries/releases/download/20260920/pdfium-musl-${PDFIUM_ARCH}.zip" && \
  echo "${PDFIUM_SHA256}  /tmp/pdfium.zip" | sha256sum -c - && \
  mkdir -p /tmp/pdfium && \
  unzip -q /tmp/pdfium.zip -d /tmp/pdfium && \
  printf '%s\n' \
    'extern void *__dso_handle;' \
    'int __cxa_atexit(void (*)(void *), void *, void *);' \
    'int atexit(void (*f)(void)) { return __cxa_atexit((void (*)(void *))f, 0, __dso_handle); }' > /tmp/shim.c && \
  gcc -shared -fPIC -o /tmp/pdfium/lib/libpdfium-shim.so /tmp/shim.c && \
  patchelf --replace-needed libc.so libc.so.6 --add-needed libpdfium-shim.so --set-rpath '$ORIGIN' /tmp/pdfium/lib/libpdfium.so && \
  install -m 0644 /tmp/pdfium/lib/libpdfium.so /out/libpdfium.so && \
  install -m 0644 /tmp/pdfium/lib/libpdfium-shim.so /out/libpdfium-shim.so && \
  rm -rf /tmp/pdfium /tmp/pdfium.zip /tmp/shim.c

# Ubuntu 26.04 only packages Ruby 3.3, but the upstream Gemfile pins ruby 4.0.10, so Ruby is built from the upstream source.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS ruby

ARG RUBY_VERSION=4.0.10
ARG RUBY_SHA256=b53eef3371fa5d3e3b74340edcd015f06d5d8853968d4e539a5264fce41ed9f1
USER root

RUN echo "*** Building Ruby ${RUBY_VERSION} ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    libffi-dev \
    libssl-dev \
    libyaml-dev \
    zlib1g-dev && \
  rm -rf /var/lib/apt/lists/* && \
  curl -fsSL -o /tmp/ruby.tar.gz "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-${RUBY_VERSION}.tar.gz" && \
  echo "${RUBY_SHA256}  /tmp/ruby.tar.gz" | sha256sum -c - && \
  mkdir -p /tmp/ruby-src && \
  tar xzf /tmp/ruby.tar.gz -C /tmp/ruby-src --strip-components=1 && \
  cd /tmp/ruby-src && \
  ./configure --prefix=/opt/ruby --disable-install-doc --disable-install-rdoc && \
  make -j"$(nproc)" && \
  make install && \
  cd / && \
  rm -rf /tmp/ruby.tar.gz /tmp/ruby-src

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
USER root

ENV \
  RAILS_ENV=production \
  NODE_ENV=production \
  BUNDLE_WITHOUT=development:test \
  BUNDLE_PATH=/app/vendor/bundle \
  BUNDLE_APP_CONFIG=/tmp/bundle \
  PATH=/opt/ruby/bin:${PATH}

COPY --from=ruby /opt/ruby /opt/ruby

RUN echo "*** Installing build dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    libpq-dev \
    libvips-dev \
    libyaml-dev \
    nodejs \
    yarnpkg && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Fetching DocuSeal ${VERSION} source ***" && \
  mkdir -p /app && \
  curl -fsSL -o /tmp/docuseal.tar.gz "https://github.com/docusealco/docuseal/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/docuseal.tar.gz -C /app --strip-components=1 && \
  rm /tmp/docuseal.tar.gz

RUN echo "*** Installing gems and building assets ***" && \
  cd /app && \
  gem install --no-document bundler && \
  bundle install --jobs 4 --retry 3 && \
  yarnpkg install --network-timeout 1000000 && \
  bundle exec bin/shakapacker && \
  rm -rf /tmp/bundle /usr/local/share/.cache /root/.cache

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

USER root

ENV \
  RAILS_ENV=production \
  RAILS_LOG_TO_STDOUT=true \
  HOME=/config \
  WORKDIR=/config/data \
  TMPDIR=/tmp \
  BUNDLE_WITHOUT=development:test \
  BUNDLE_PATH=/app/vendor/bundle \
  BUNDLE_APP_CONFIG=/tmp/bundle \
  BOOTSNAP_CACHE_DIR=/tmp/bootsnap \
  OPENSSL_CONF=/etc/openssl_legacy.cnf \
  VIPS_MAX_COORD=17000 \
  VIPS_BLOCK_UNTRUSTED=1 \
  MALLOC_CONF=dirty_decay_ms:1000,narenas:2,background_thread:true \
  PATH=/opt/ruby/bin:${PATH}

COPY --from=ruby /opt/ruby /opt/ruby

# UNVERIFIED: runtime packages. onnxruntime (libonnxruntime.so.1) is not packaged here yet and must be provided before the app can run.
RUN echo "*** Installing runtime dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    fontconfig \
    fonts-crosextra-carlito \
    fonts-liberation \
    libffi8 \
    libjemalloc2 \
    libleptonica6 \
    libpq5 \
    libssl3t64 \
    libvips42t64 \
    libyaml-0-2 \
    zlib1g && \
  rm -rf /var/lib/apt/lists/*

# Upstream expects the legacy OpenSSL providers; content is from upstream's Alpine setup and UNVERIFIED for Ubuntu.
RUN printf '%s\n' \
    'openssl_conf = openssl_init' \
    '.include /etc/ssl/openssl.cnf' \
    '[openssl_init]' \
    'providers = provider_sect' \
    '[provider_sect]' \
    'default = default_sect' \
    'legacy = legacy_sect' \
    '[default_sect]' \
    'activate = 1' \
    '[legacy_sect]' \
    'activate = 1' > /etc/openssl_legacy.cnf

COPY --from=build /app /app
COPY --from=download /out/libpdfium.so /usr/lib/libpdfium.so
COPY --from=download /out/libpdfium-shim.so /usr/lib/libpdfium-shim.so
COPY --from=download /out/fonts/ /usr/share/fonts/docuseal/
COPY --from=download /out/model.onnx /usr/share/docuseal/model.onnx

# /app/tmp and /app/log are read-only at runtime; point them at /tmp (created by start.sh).
# db/schema.rb is PostgreSQL-only and cannot be loaded into SQLite, so it is removed and the SQLite database is built from the migrations.
# UNVERIFIED: the model path /usr/share/docuseal/model.onnx must be wired to the app's configured model path.
COPY --from=download /out/licenses/ /usr/share/licenses/docuseal/
RUN echo "*** Finalising image ***" && \
  cp /app/LICENSE /app/LICENSE_ADDITIONAL_TERMS /usr/share/licenses/docuseal/ && \
  rm -rf /app/tmp /app/log && \
  rm -f /app/db/schema.rb && \
  ln -s /tmp/app-tmp /app/tmp && \
  ln -s /tmp/app-log /app/log && \
  fc-cache -f && \
  chown -R root:root /app && chmod -R a+rX /app

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config
WORKDIR /app
