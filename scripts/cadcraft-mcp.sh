#!/usr/bin/env bash
# Start the CADCraft MCP server (stdio) for Claude Code.
# If cadcraft-cli is not installed, download the pinned release from
# github.com/storytold/cadcraft, verify its SHA-256, and install it under
# ~/.local/share/cadcraft (Linux x86_64 / aarch64 only).
# All log output goes to stderr: stdout belongs to the MCP protocol.
set -euo pipefail

VERSION="0.21.0"
declare -A SHA256=(
  [x86_64]="b636a7e7e5a417f3f3425167013b848a9829b961f21372603654a5523524dff4"
  [aarch64]="30bef41575004048383aaa0c41009aadc2413dc34ae816d288262d5fb3a515f7"
)

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PREFIX="${CADCRAFT_PREFIX:-$HOME/.local/share/cadcraft/$VERSION}"
READ_ROOT="${CADCRAFT_READ_ROOT:-$ROOT/cad}"
WRITE_ROOT="${CADCRAFT_WRITE_ROOT:-$ROOT/cad/out}"

find_cli() {
  if [[ -x "$PREFIX/bin/cadcraft-cli" ]]; then echo "$PREFIX/bin/cadcraft-cli"
  elif command -v cadcraft-cli >/dev/null 2>&1; then command -v cadcraft-cli
  fi
}

install_cli() {
  local arch os file url tmp
  os="$(uname -s)"; arch="$(uname -m)"
  [[ "$arch" == "arm64" ]] && arch="aarch64"
  if [[ "$os" != "Linux" || -z "${SHA256[$arch]:-}" ]]; then
    echo "cadcraft-mcp: no automatic install for $os/$arch; install CADCraft from" \
         "https://github.com/storytold/cadcraft/releases and put cadcraft-cli on PATH" >&2
    exit 1
  fi
  file="cadcraft-$VERSION-linux-$arch.tar.gz"
  url="https://github.com/storytold/cadcraft/releases/download/v$VERSION/$file"
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' RETURN
  echo "cadcraft-mcp: downloading $file" >&2
  curl -sSfL -o "$tmp/$file" "$url"
  echo "${SHA256[$arch]}  $tmp/$file" | sha256sum -c --quiet - >&2
  mkdir -p "$tmp/x" "$PREFIX"
  tar -xzf "$tmp/$file" -C "$tmp/x"
  cp -r "$tmp/x/cadcraft-$VERSION-linux-$arch/." "$PREFIX/"
}

CLI="$(find_cli)"
if [[ -z "$CLI" ]]; then install_cli; CLI="$PREFIX/bin/cadcraft-cli"; fi

mkdir -p "$READ_ROOT" "$WRITE_ROOT"
exec "$CLI" mcp --automation-read-root "$READ_ROOT" --automation-write-root "$WRITE_ROOT" "$@"
