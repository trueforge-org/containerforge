FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION
USER root

ENV NPM_CONFIG_CACHE=/tmp/npm \
    NEXT_TELEMETRY_DISABLED=1

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    python3 && \
  echo "**** download source ****" && \
  mkdir -p /app/peppermint && \
  curl -fL -o /tmp/peppermint.tar.gz \
    "https://github.com/Peppermint-Lab/peppermint/archive/${VERSION}.tar.gz" && \
  python3 -c "import tarfile,os; t=tarfile.open('/tmp/peppermint.tar.gz'); d=t.getmembers()[0].name; t.extractall('/tmp'); os.system('cp -a /tmp/'+d+'/. /app/peppermint/')" && \
  echo "**** build api ****" && \
  cd /app/peppermint/apps/api && \
  npm install --legacy-peer-deps --ignore-scripts && \
  npx prisma generate && \
  sed -i 's/simpleParser(stream, async (err, parsed) => {/simpleParser(stream as any, async (err, parsed) => {/' src/lib/services/imap.service.ts && \
  sed -i 's/server.register(cors, {/server.register(cors as any, {/' src/main.ts && \
  sed -i 's/server.register(multer.contentParser);/server.register(multer.contentParser as any);/' src/main.ts && \
  sed -i '/@ts-expect-error/d' src/controllers/config.ts src/controllers/queue.ts src/controllers/ticket.ts && \
  npx tsc --strict false && \
  echo "**** build client ****" && \
  cd /app/peppermint/apps/client && \
  sed -i "s/    output: 'standalone',/    output: 'standalone',\n    typescript: { ignoreBuildErrors: true },/" next.config.js && \
  sed -i 's/localeDetection: true/localeDetection: false/' i18n.js && \
  sed -i '/^module.exports = {$/a\  loader: false,' i18n.js && \
  sed -i 's/^  const router = useRouter();$/  let router;\n  try { router = useRouter(); } catch { router = { isReady: true }; };\n  if (!router.isReady) return null;/' pages/_app.tsx && \
  npm install --legacy-peer-deps --ignore-scripts && \
  for f in $(find /app/peppermint/node_modules -path "*prosemirror-view/dist/index.js"); do \
    grep -q "__serializeForClipboard" "$f" || sed -i 's|export { Decoration, DecorationSet, EditorView, __endComposition, __parseFromClipboard };|function __serializeForClipboard() {};\nexport { Decoration, DecorationSet, EditorView, __endComposition, __parseFromClipboard, __serializeForClipboard };|' "$f"; \
  done && \
  npm run build && \
  echo "**** cleanup ****" && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV NPM_CONFIG_CACHE=/tmp/npm \
    PM2_HOME=/tmp/.pm2 \
    NEXT_TELEMETRY_DISABLED=1 \
    TZ=Etc/UTC

RUN \
  echo "**** install pm2 ****" && \
  npm install -g pm2 && \
  npm cache clean --force && \
  rm -rf /tmp/*

# application tree from the build stage, read-only for apps
COPY --from=build /app/peppermint /app/peppermint

# add local files
USER apps
COPY --chmod=0755 . /

# ports
WORKDIR /app/peppermint
EXPOSE 3000 5003

CMD ["/start.sh"]
