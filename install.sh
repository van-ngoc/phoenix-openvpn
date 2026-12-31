#!/usr/bin/env bash
set -euo pipefail
command -v phxc >/dev/null || { echo "Installez d'abord Phoenix-Lang (phxc)." >&2; exit 1; }
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/phoenix-openvpn"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$APP_DIR" "$BIN_DIR" "$DESKTOP_DIR"
phxc --check app.phx >/dev/null
phxc build app.phx --prod --output "$APP_DIR/phoenix-openvpn" >/dev/null
test -x "$APP_DIR/phoenix-openvpn"
install -m 0644 app.phx backend.phx frontend.phx README.md INSTALL.md "$APP_DIR/"
mkdir -p "$APP_DIR/Engine"
install -m 0644 Engine/*.phx "$APP_DIR/Engine/"
install -m 0755 launch.sh "$APP_DIR/launch.sh"
ln -sf "$APP_DIR/launch.sh" "$BIN_DIR/phoenix-openvpn"
desktop_path=${APP_DIR//&/\\&}
desktop_path=${desktop_path//|/\\|}
sed "s|@APP_DIR@|$desktop_path|g" phoenix-openvpn.desktop > "$DESKTOP_DIR/phoenix-openvpn.desktop"
chmod 0644 "$DESKTOP_DIR/phoenix-openvpn.desktop"
if command -v desktop-file-validate >/dev/null; then
    desktop-file-validate "$DESKTOP_DIR/phoenix-openvpn.desktop"
fi
printf 'Installé dans %s\n' "$APP_DIR"
