#!/usr/bin/env bash

# next start writes its image cache under .next/cache, which is a symlink to /tmp/next-cache
mkdir -p /tmp/next-cache

cd /app/lingva || exit 1

# the app was built with the apt Node 22 in /usr/bin; the base image's node (26) breaks next's bundled jsonwebtoken (SlowBuffer is gone)
export PATH="/usr/bin:${PATH}"

# UNVERIFIED: next flags for the Next.js version in the lockfile
exec ./node_modules/.bin/next start -H 0.0.0.0 -p 3000 "$@"
