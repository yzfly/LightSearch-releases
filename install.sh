#!/bin/sh
set -eu
repo=yzfly/LightSearch-releases
version=0.1.0
case "$(uname -s)" in
  Linux) platform=linux ;;
  Darwin) platform=darwin ;;
  *) echo "Use the Windows ZIP on GitHub Releases." >&2; exit 1 ;;
esac
case "$(uname -m)" in
  x86_64|amd64) arch=x64 ;;
  arm64|aarch64) arch=arm64 ;;
  *) echo "Unsupported CPU: $(uname -m)" >&2; exit 1 ;;
esac
case "${LIGHTSEARCH_VARIANT:-http}" in
  http) variant= ;;
  webview)
    [ "$platform-$arch" = linux-x64 ] || { echo "WebView requires Linux x64" >&2; exit 1; }
    variant=-webview ;;
  *) echo 'Expected LIGHTSEARCH_VARIANT=http or webview' >&2; exit 1 ;;
esac
asset=lightsearch-$version-$platform-$arch$variant.tar.gz
dest=${LIGHTSEARCH_BIN_DIR:-"$HOME/.local/bin"}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for file in "$asset" SHA256SUMS; do
  if [ -n "${LIGHTSEARCH_DIST:-}" ]; then
    cp "$LIGHTSEARCH_DIST/$file" "$tmp/$file"
  else
    curl -fsSL --retry 3 --proto '=https' "https://github.com/$repo/releases/download/v$version/$file" -o "$tmp/$file"
  fi
done
(
  cd "$tmp"
  awk -v name="$asset" '$2==name { print; found=1 } END {exit !found}' SHA256SUMS > expected
  if command -v sha256sum >/dev/null; then sha256sum -c expected; else shasum -a 256 -c expected; fi
  tar -xzf "$asset" lightsearch
  ./lightsearch --version
)
mkdir -p "$dest"
install -m 755 "$tmp/lightsearch" "$dest/lightsearch"
echo "Installed $dest/lightsearch"
case ":$PATH:" in
  *":$dest:"*) ;;
  *) echo "Add to your shell profile: export PATH=\"$dest:\$PATH\"" ;;
esac
