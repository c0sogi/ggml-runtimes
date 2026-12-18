#!/usr/bin/env bash
# Installs the ccache release pinned in versions.json (checked against its SHA-256) and points it at the
# job's cache folder, which the workflow restores before the build and saves after it.
set -euo pipefail
case "$(uname -s)" in
  Linux) name="ccache-$CCACHE_VERSION-linux-x86_64-musl-static" ;;
  Darwin) name="ccache-$CCACHE_VERSION-darwin" ;;
  *) echo "unsupported OS $(uname -s)" >&2; exit 1 ;;
esac
tmp="${RUNNER_TEMP:-/tmp}/ccache"
mkdir -p "$tmp"
curl -sSfL -o "$tmp/$name.tar.gz" "https://github.com/ccache/ccache/releases/download/v$CCACHE_VERSION/$name.tar.gz"
if command -v sha256sum > /dev/null; then
  echo "$CCACHE_SHA256  $tmp/$name.tar.gz" | sha256sum -c -
else
  echo "$CCACHE_SHA256  $tmp/$name.tar.gz" | shasum -a 256 -c -
fi
tar -xzf "$tmp/$name.tar.gz" -C "$tmp"
exe=$(find "$tmp" -name ccache -type f -perm -u+x | head -n 1)
[ -n "$exe" ] || { echo "ccache not found in $name.tar.gz" >&2; exit 1; }
dirname "$exe" >> "$GITHUB_PATH"
echo "CCACHE_DIR=$GITHUB_WORKSPACE/.ccache" >> "$GITHUB_ENV"
echo "CCACHE_BASEDIR=$GITHUB_WORKSPACE" >> "$GITHUB_ENV"
"$exe" --version | sed -n 1p
