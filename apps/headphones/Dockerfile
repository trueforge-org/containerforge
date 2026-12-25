FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION

ENV PYTHONDONTWRITEBYTECODE=1

USER root

# runtime packages (apt versions are not tied to VERSION; UNVERIFIED that the 26.04 archive has shntool)
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ffmpeg \
      flac \
      shntool \
 && rm -rf /var/lib/apt/lists/*

# download the source archive (v0.6.4 has no release binary; dependencies are vendored under lib/)
# The replacements are for Python 3.14 and 3.15, which removed pkgutil.get_loader, sqlite3.version, glob.glob1
# and FancyURLopener (its subclasses are unused). Each grep fails the build once upstream changes that line.
RUN mkdir -p /app/headphones \
 && curl -fsSL -o /tmp/headphones.tar.gz \
      "https://github.com/rembo10/headphones/archive/refs/tags/${VERSION}.tar.gz" \
  && tar xzf /tmp/headphones.tar.gz -C /app/headphones --strip-components=1 \
 && cd /app/headphones \
 && grep -q '^import pkgutil$' lib/confuse/util.py \
 && grep -q 'loader = pkgutil.get_loader(name)$' lib/confuse/util.py \
 && sed -i -e 's/^import pkgutil$/import importlib.util/' \
      -e 's/pkgutil\.get_loader(name)$/getattr(importlib.util.find_spec(name), "loader", None)/' lib/confuse/util.py \
 && grep -q ', sqlite3.version)$' headphones/__init__.py \
 && sed -i '/, sqlite3\.version)$/d' headphones/__init__.py \
 && grep -qF "glob.glob1(self.path, '*')" headphones/cuesplit.py \
 && sed -i "s/glob\.glob1(self\.path, '\*')/glob.glob('*', root_dir=self.path)/" headphones/cuesplit.py \
 && grep -q '^class HeadphonesURLopener(urllib.request.FancyURLopener):$' headphones/classes.py \
 && grep -q '^class SearchResult:$' headphones/classes.py \
 && sed -i '/^class HeadphonesURLopener/,/^class SearchResult:/{/^class SearchResult:/!d}' headphones/classes.py \
 \
 # license from the archive
 && mkdir -p /usr/share/licenses/headphones \
 && cp /app/headphones/LICENSE /usr/share/licenses/headphones/LICENSE \
 \
 # permissions and cleanup
 && chown -R root:root /app/headphones \
 && chmod -R 755 /app/headphones \
 && rm -rf /tmp/*

# run as 568
USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 8181
VOLUME ["/config"]
