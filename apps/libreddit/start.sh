#!/usr/bin/env bash

# an empty LIBREDDIT_* variable counts as unset so the app's own default applies
for var in $(env | grep -o '^LIBREDDIT_[A-Za-z0-9_]*'); do
  if [ -z "${!var}" ]; then
    unset "${var}"
  fi
done

cd /app/libreddit || exit 1
exec /app/libreddit/libreddit
