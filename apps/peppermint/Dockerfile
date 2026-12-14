# UNVERIFIED: base is python per the draft; the porter table maps Node to ubuntu. Reviewer decides.
# UNVERIFIED: runtime env vars, listen addresses and cache paths are not yet read from upstream source.

FROM ghcr.io/trueforge-org/python:3.15.2 AS build

ARG VERSION
USER root

ENV NPM_CONFIG_CACHE=/tmp/npm \
    YARN_CACHE_FOLDER=/tmp/yarn \
    COREPACK_HOME=/tmp/corepack \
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
  tar xzf /tmp/peppermint.tar.gz -C /app/peppermint --strip-components=1 && \
  echo "**** build api ****" && \
  cd /app/peppermint/apps/api && \
  npm install --legacy-peer-deps && \
  npm install --legacy-peer-deps --no-save @types/imap@0.8.42 @types/mailparser@3.4.5 && \
  npx prisma generate && \
  npm run build && \
  echo "**** build client ****" && \
  # upstream pins yarn 4 via package.json "packageManager"; the base Node no longer bundles corepack
  # renovate: datasource=npm depName=corepack
  npm install -g --force corepack@0.36.0 && \
  corepack enable && \
  cd /app/peppermint/apps/client && \
  # upstream passes an unknown "data" option to draggable(); the library takes getInitialData
  sed -i "s/data: { ticketId: ticket.id } as const,/getInitialData: () => ({ ticketId: ticket.id }),/" @/shadcn/components/tickets/TicketKanban.tsx && \
  grep -q "getInitialData: () => ({ ticketId: ticket.id })" @/shadcn/components/tickets/TicketKanban.tsx && \
  # upstream reads ticket.detail and ticket.note in useTicketActions.ts but the Ticket type omits them
  sed -i "s/^  isComplete: boolean;$/  isComplete: boolean;\n  detail?: string;\n  note?: string;/" @/shadcn/types/tickets.ts && \
  grep -q "detail?: string;" @/shadcn/types/tickets.ts && \
  # @blocknote/core imports __serializeForClipboard from prosemirror-view;
  # the yarn.lock resolution predates that export, so install a compatible version
  YARN_ENABLE_SCRIPTS=false yarn install && \
  npm install --no-save prosemirror-view@1.33.0 && \
  yarn build && \
  echo "**** cleanup ****" && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/python:3.15.2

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
