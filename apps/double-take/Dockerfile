# Multi-stage build for double-take.
# Stage 1: recognizer models (dlib face detection/recognition models).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS recognizer-models

USER root
RUN apt-get update && \
    apt-get install -y --no-install-recommends --fix-missing wget bzip2 ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt/recognizer/models
RUN wget -q https://github.com/davisking/dlib-models/raw/master/shape_predictor_5_face_landmarks.dat.bz2 && \
    wget -q https://github.com/davisking/dlib-models/raw/master/dlib_face_recognition_resnet_model_v1.dat.bz2 && \
    wget -q https://github.com/davisking/dlib-models/raw/master/mmod_human_face_detector.dat.bz2 && \
    wget -q https://github.com/Kagami/go-face-testdata/raw/master/models/shape_predictor_68_face_landmarks.dat && \
    bunzip2 *.bz2 && \
    rm -f *.bz2

# Stage 2: recognizer binary (Go + go-face via CGO). Built on the ubuntu base so
# we avoid the EOL golang:1.20-buster image.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS recognizer

ARG VERSION
USER root
ENV GOCACHE=/tmp/go-cache

RUN apt-get update && \
    apt-get install -y --no-install-recommends --fix-missing \
      gcc g++ git make pkg-config libdlib-dev liblapack-dev \
      libjpeg-turbo8-dev gfortran ca-certificates curl wget bzip2 libopenblas-dev && \
    ln -sf /usr/lib/x86_64-linux-gnu/libblas.so /usr/lib/x86_64-linux-gnu/libcblas.so && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /src /out && \
    curl -fsSL -o /tmp/src.tgz "https://github.com/skrashevich/double-take/archive/refs/tags/v${VERSION}.tar.gz" && \
    tar xzf /tmp/src.tgz -C /src --strip-components=1 && \
    rm -f /tmp/src.tgz

WORKDIR /src/recognizer
RUN CGO_ENABLED=1 go build -trimpath -ldflags "-s -w" -o /out/recognizer .

# Stage 3: Node API. better-sqlite3 and @napi-rs/canvas are native modules,
# built with the toolchain on the ubuntu base (go/node present there).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS api

ARG VERSION
USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends --fix-missing \
      build-essential python3 ccache \
      libcairo2-dev libpango1.0-dev libjpeg-turbo8-dev libgif-dev librsvg2-dev \
      ca-certificates curl wget && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /double-take && \
    curl -fsSL -o /tmp/src.tgz "https://github.com/skrashevich/double-take/archive/refs/tags/v${VERSION}.tar.gz" && \
    tar xzf /tmp/src.tgz -C /double-take --strip-components=1 && \
    rm -f /tmp/src.tgz

# better-sqlite3 ^8.x does not compile against Node 26's V8/NAPI; use a release
# that ships prebuilt binaries for Node 26.
RUN sed -i 's/"better-sqlite3": "\^8.2.0"/"better-sqlite3": "^12.0.0"/' /double-take/api/package.json

WORKDIR /double-take/api
RUN npm install && \
    npm cache clean --force

# Stage 4: Vue frontend (Vite build).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS frontend

ARG VERSION
USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates curl wget && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /src && \
    curl -fsSL -o /tmp/src.tgz "https://github.com/skrashevich/double-take/archive/refs/tags/v${VERSION}.tar.gz" && \
    tar xzf /tmp/src.tgz -C /src --strip-components=1 && \
    rm -f /tmp/src.tgz

WORKDIR /src/frontend
RUN npm install && \
    npm run build

# Final runtime stage.
FROM ghcr.io/trueforge-org/python:3.15.2

ARG VERSION
USER root

# Runtime libraries for canvas and the recognizer.
RUN apt-get update && \
    apt-get install -y --no-install-recommends --fix-missing \
      libcairo2 libpango-1.0-0 libjpeg-turbo8 libgif7 librsvg2-2 \
      libdlib20.0 libblas3 liblapack3 libopenblas0 && \
    rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production \
    CONFIG_PATH=/config/storage/config

COPY --from=api /double-take /double-take
COPY --from=frontend /src/frontend/dist /double-take/frontend/dist
COPY --from=recognizer /out/recognizer /usr/local/bin/recognizer
COPY --from=recognizer-models /opt/recognizer/models /opt/recognizer/models

RUN chmod +x /usr/local/bin/recognizer && \
    rm -rf /tmp/* /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config
WORKDIR /double-take
