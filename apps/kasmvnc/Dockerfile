FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS wwwstage

ARG KASM_NOVNC_VERSION
USER root

RUN \
  echo "**** build clientside ****" && \
  apt-get update && apt-get install -y --no-install-recommends bzip2 && \
  export QT_QPA_PLATFORM=offscreen && \
  export QT_QPA_FONTDIR=/usr/share/fonts && \
  mkdir /src && \
  cd /src && \
  wget https://github.com/kasmtech/noVNC/tarball/${KASM_NOVNC_VERSION} -O - \
    | tar  --strip-components=1 -xz && \
  npm install --legacy-peer-deps --ignore-scripts

RUN \
  echo "**** organize output ****" && \
  mkdir /build-out && \
  cd /src && \
  rm -rf node_modules/ && \
  cp -R ./* /build-out/ && \
  cd /build-out && \
  rm *.md && \
  rm AUTHORS && \
  if [ -f index.html ]; then cp index.html vnc.html; elif [ -f vnc.html ]; then cp vnc.html index.html; fi && \
  mkdir Downloads

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS buildstage

ARG VERSION
ARG XORG_VER
USER root

COPY --from=wwwstage /build-out /www

RUN \
    echo "**** install build deps ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        autoconf \
        automake \
        cmake \
        libudev-dev \
        xfonts-base \
        xfonts-75dpi \
        xfonts-100dpi \
        libdrm-dev \
        libepoxy-dev \
        libfreetype-dev \
        libjpeg-turbo8-dev \
        libjpeg-turbo8 \
        libturbojpeg0-dev \
        libpciaccess-dev \
        libtool \
        libwebp-dev \
        libx11-dev \
        libxau-dev \
        libxcb1-dev \
        libxcursor-dev \
        libxdmcp-dev \
        libxext-dev \
        libxfont-dev \
        libxkbfile-dev \
        libxrandr-dev \
        libxshmfence-dev \
        libxtst-dev \
        libgl1-mesa-dev \
        libgl1-mesa-dri \
        libgbm-dev \
        libavcodec-dev \
        libavformat-dev \
        libavutil-dev \
        libva-dev \
        libfmt-dev \
        libyuv-dev \
        libswscale-dev \
        libcpuid-dev \
        libtbb-dev \
        meson \
        pkg-config \
        nettle-dev \
        libssl-dev \
        libpixman-1-dev \
        libpam0g-dev \
        libcrypt-dev \
        procps \
        passwd \
        libwayland-dev \
        wayland-protocols \
        libxcb-util-dev \
        libxcb-image0-dev \
        libxcb-keysyms1-dev \
        libxcb-render-util0-dev \
        libxcb-icccm4-dev \
        xinit \
        x11-xkb-utils \
        xkb-data \
        xserver-xorg-core \
        xserver-xorg-dev \
        xtrans-dev \
        xutils-dev && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN \
  echo "**** skip custom libjpeg-turbo build (system package used) ****"

WORKDIR /
RUN \
  echo "**** build kasmvnc ****" && \
  git clone https://github.com/kasmtech/KasmVNC.git src && \
  cd src && \
  git checkout -f "v${VERSION}" && \
  sed -i \
    -e '/find_package(FLTK/s@^@#@' \
    -e '/add_subdirectory(tests/s@^@#@' \
    -e '/cmake_policy(SET CMP0022 OLD)/s@^@#@' \
    CMakeLists.txt && \
  cmake \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DBUILD_VIEWER:BOOL=OFF \
    -DENABLE_GNUTLS:BOOL=OFF \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    . && \
  make -j4 && \
  echo "**** build xorg ****" && \
  wget --no-check-certificate \
    -O /tmp/xorg-server-${XORG_VER}.tar.gz \
    "https://www.x.org/archive/individual/xserver/xorg-server-${XORG_VER}.tar.gz" && \
  tar --strip-components=1 \
    -C unix/xserver \
    -xf /tmp/xorg-server-${XORG_VER}.tar.gz && \
  cd unix/xserver && \
  patch -Np1 -i ../xserver21.patch && \
  patch -s -p0 < ../CVE-2022-2320-v1.20.patch && \
  autoreconf -i && \
  ./configure \
    --disable-config-hal \
    --disable-config-udev \
    --disable-dmx \
    --disable-dri \
    --disable-dri2 \
    --disable-kdrive \
    --disable-static \
    --disable-xephyr \
    --disable-xinerama \
    --disable-xnest \
    --disable-xorg \
    --disable-xvfb \
    --disable-xwayland \
    --disable-xwin \
    --enable-dri3 \
    --enable-glx \
    --prefix=/opt/kasmweb \
    --with-default-font-path="/usr/share/fonts/X11/misc,/usr/share/fonts/X11/cyrillic,/usr/share/fonts/X11/100dpi/:unscaled,/usr/share/fonts/X11/75dpi/:unscaled,/usr/share/fonts/X11/Type1,/usr/share/fonts/X11/100dpi,/usr/share/fonts/X11/75dpi,built-ins" \
    --without-dtrace \
    --with-sha1=libcrypto \
    --with-xkb-bin-directory=/usr/bin \
    --with-xkb-output=/var/lib/xkb \
    --with-xkb-path=/usr/share/X11/xkb && \
  find . -name "Makefile" -exec sed -i 's/-Werror=array-bounds//g' {} \; && \
  echo "**** build without libvnc, the module for a full Xorg server, which can not link the static libturbojpeg ****" && \
  make -j4 libvnc_la_LTLIBRARIES=

RUN \
  echo "**** generate final output ****" && \
  cd /src && \
  mkdir -p xorg.build/bin && \
  cd xorg.build/bin/ && \
  ln -s /src/unix/xserver/hw/vnc/Xvnc Xvnc && \
  cd .. && \
  mkdir -p man/man1 && \
  touch man/man1/Xserver.1 && \
  cp /src/unix/xserver/hw/vnc/Xvnc.man man/man1/Xvnc.1 && \
  mkdir lib && \
  cd lib && \
  ln -s "/usr/lib/$(uname -m)-linux-gnu/dri" dri && \
  cd /src && \
  mkdir -p builder/www && \
  cp -ax /www/* builder/www/ && \
  make servertarball && \
  mkdir /build-out && \
  tar xzf \
    kasmvnc-Linux*.tar.gz \
    -C /build-out/

# nodejs builder
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS nodebuilder
ARG KCLIENT_RELEASE
USER root

RUN \
    echo "**** install build deps ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        g++ \
        gcc \
        make \
        libpulse-dev \
        python3 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN \
  echo "**** grab source ****" && \
  mkdir -p /kclient && \
  curl -fL -o /tmp/kclient.tar.gz \
    "https://github.com/linuxserver/kclient/archive/refs/tags/${KCLIENT_RELEASE}.tar.gz" && \
  tar xf /tmp/kclient.tar.gz -C /kclient/ --strip-components=1

RUN \
  echo "**** install node modules ****" && \
  cd /kclient && \
  npm install --ignore-scripts && \
  sed -i 's/callback->GetIsolate()/v8::Isolate::GetCurrent()/g' node_modules/pulseaudio2/src/*.cc && \
  npm rebuild && \
  rm -f package-lock.json

# runtime stage
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
ARG TARGETARCH
ARG KASMBINS_RELEASE
USER root
LABEL "com.kasmweb.image"="true"

# env
ENV DISPLAY=:1 \
    PERL5LIB=/usr/local/bin \
    OMP_WAIT_POLICY=PASSIVE \
    GOMP_SPINCOUNT=0 \
    HOME=/config \
    START_DOCKER=true \
    PULSE_RUNTIME_PATH=/tmp/pulse \
    NVIDIA_DRIVER_CAPABILITIES=all

# copy over build output
COPY --from=nodebuilder /kclient /kclient
RUN rm -f /usr/local/man
COPY --from=buildstage /build-out/ /

# rebuild kclient native modules for current node version
RUN \
    echo "**** rebuild kclient for runtime node version ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        libpulse-dev && \
    cd /kclient && \
    HOME=/tmp/npm-home npm rebuild && \
    rm -rf /tmp/npm-home /config/.cache /config/.npm 2>/dev/null || true && \
    apt-get remove -y build-essential && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN \
    echo "**** install deps ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        cups \
        cups-client \
        dbus-x11 \
        docker.io \
        docker-compose \
        dunst \
        ffmpeg \
        fonts-noto \
        fonts-noto-color-emoji \
        fuse-overlayfs \
        iproute2 \
        libgcc-s1 \
        libgomp1 \
        libjpeg-turbo8 \
        libnotify-bin \
        libstdc++6 \
        libcpuid18 \
        libfmt10 \
        libva2 \
        libva-drm2 \
        libyuv0 \
        libtbb12 \
        libwebp7 \
        libxfont2 \
        libxshmfence1 \
        util-linux \
        libgl1-mesa-dri \
        libgbm1 \
        libgl1 \
        mesa-vulkan-drivers \
        nginx \
        openbox \
        openssh-client \
        openssl \
        pciutils \
        libpixman-1-0 \
        pulseaudio \
        pulseaudio-utils \
        python3-xdg \
        python3 \
        x11-xkb-utils \
        vulkan-tools \
        xauth \
        xserver-xorg-video-amdgpu \
        xserver-xorg-video-ati \
        xserver-xorg-video-nouveau \
        xserver-xorg-video-qxl \
        xkb-data \
        xterm && \
    if [ "$TARGETARCH" = "amd64" ]; then \
        echo "**** install intel/x86 only deps ****" && \
        apt-get install -y --no-install-recommends \
            intel-media-va-driver \
            xserver-xorg-video-intel ; \
    fi && \
    echo "**** filesystem setup ****" && \
    ln -s /usr/local/share/kasmvnc /usr/share/kasmvnc && \
    ln -s /usr/local/etc/kasmvnc /etc/kasmvnc && \
    ln -s /usr/local/lib/kasmvnc /usr/lib/kasmvncserver && \
    mkdir -p /var/lib/nginx/body /var/lib/nginx/fastcgi /var/lib/nginx/proxy /var/lib/nginx/scgi /var/lib/nginx/uwsgi && \
    chown -R apps:apps /var/lib/nginx && \
    mkdir -p /etc/nginx/conf.d && \
    chown -R apps:apps /etc/nginx/conf.d && \
    mkdir -p /var/log/nginx && \
    chown -R apps:apps /var/log/nginx && \
    sed -i 's|pid /run/nginx.pid;|pid /tmp/nginx.pid;|g' /etc/nginx/nginx.conf && \
    sed -i \
        -e 's|error_log /var/log/nginx/error.log;|error_log /tmp/nginx-error.log;|g' \
        -e 's|access_log /var/log/nginx/access.log;|access_log /tmp/nginx-access.log;|g' \
        -e 's|include /etc/nginx/conf.d/\*.conf;|include /etc/nginx/conf.d/*.conf;\n\tinclude /tmp/nginx-conf.d/*.conf;|g' \
        /etc/nginx/nginx.conf && \
    echo "**** openbox tweaks ****" && \
    sed -i \
        -e 's/NLIMC/NLMC/g' \
        -e 's|</applications>|  <application class="*"><maximized>yes</maximized></application>\n</applications>|' \
        -e 's|</keyboard>|  <keybind key="C-S-d"><action name="ToggleDecorations"/></keybind>\n</keyboard>|' \
        /etc/xdg/openbox/rc.xml && \
    echo "**** user perms ****" && \
    echo "apps:apps" | chpasswd && \
    usermod -s /bin/bash apps && \
    groupadd wheel && \
    echo '%wheel ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/wheel && \
    adduser apps wheel && \
    echo "**** kasm support ****" && \
    (id kasm-user >/dev/null 2>&1 || useradd \
        -u 1000 -U \
        -d /home/kasm-user \
        -s /bin/bash kasm-user) && \
    echo "kasm-user:kasm" | chpasswd && \
    adduser kasm-user wheel && \
    mkdir -p /home/kasm-user && \
    chown 1000:1000 /home/kasm-user && \
    mkdir -p /var/run/pulse && \
    chown 1000:root /var/run/pulse && \
    mkdir -p /kasmbins && \
    curl -s https://kasm-ci.s3.amazonaws.com/kasmbins-$TARGETARCH-${KASMBINS_RELEASE}.tar.gz \
        | tar xzvf - -C /kasmbins/ && \
    chmod +x /kasmbins/* && \
    chown -R 1000:1000 /kasmbins && \
    chown 1000:1000 /usr/share/kasmvnc/www/Downloads && \
    mkdir -p /dockerstartup && \
    echo "**** dind support ****" && \
    addgroup --system dockremap && \
    adduser --system --ingroup dockremap dockremap && \
    echo 'dockremap:165536:65536' >> /etc/subuid && \
    echo 'dockremap:165536:65536' >> /etc/subgid && \
    curl -o \
    /usr/local/bin/dind -L \
        https://raw.githubusercontent.com/moby/moby/master/hack/dind && \
    chmod +x /usr/local/bin/dind && \
    usermod -aG docker apps && \
    echo 'hosts: files dns' > /etc/nsswitch.conf && \
    echo "**** theme ****" && \
    (curl -s https://raw.githubusercontent.com/thelamer/lang-stash/master/theme.tar.gz \
        | tar xzvf - -C /usr/share/themes/Clearlooks/openbox-3/) || echo "theme download failed, skipping" && \
    echo "**** cleanup ****" && \
    rm -rf \
        /tmp/* && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 ./root/ /
COPY --chmod=0755 . /


# ports and volumes
EXPOSE 3000 3001
VOLUME /config

WORKDIR /config
