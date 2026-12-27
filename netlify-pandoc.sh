#!/usr/bin/env bash

PANDOC_URL="https://github.com/jgm/pandoc/releases/download/3.15/pandoc-3.15-1-amd64.deb"

set -o errexit

# We use $DEPLOY_URL to detect the Netlify environment.
if [ -v DEPLOY_URL ]; then
  : ${NETLIFY_BUILD_BASE="/opt/buildhome"}
else
  : ${NETLIFY_BUILD_BASE="$PWD/buildhome"}
fi

NETLIFY_CACHE_DIR="$NETLIFY_BUILD_BASE/cache"
PANDOC_DIR="$NETLIFY_CACHE_DIR/pandoc"
PANDOC_DEB="`basename "$PANDOC_URL"`"
PANDOC_SUCCESS="$NETLIFY_CACHE_DIR/${PANDOC_DEB}-success"
PANDOC_BIN="$PANDOC_DIR/usr/bin"

if [ ! -e "$PANDOC_SUCCESS" ]; then
  curl -fsSL --retry 5 --retry-delay 2 --retry-all-errors "$PANDOC_URL" -o "$PANDOC_DEB"
  rm -rf "$PANDOC_DIR"
  dpkg -x "$PANDOC_DEB" "$PANDOC_DIR"
  rm -f "$PANDOC_DEB"
  touch "$PANDOC_SUCCESS"
fi

exec "$PANDOC_BIN/pandoc" "$@"
