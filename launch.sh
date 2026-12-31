#!/usr/bin/env bash
set -euo pipefail
script_path=$(readlink -f "$0")
app_dir=$(cd "$(dirname "$script_path")" && pwd)
bin_path="$app_dir/phoenix-openvpn"
if [[ ! -x "$bin_path" ]]; then
    installed_bin="${XDG_DATA_HOME:-$HOME/.local/share}/phoenix-openvpn/phoenix-openvpn"
    if [[ -x "$installed_bin" ]]; then
        bin_path="$installed_bin"
    elif command -v phxc >/dev/null && [[ -f "$app_dir/app.phx" ]]; then
        phxc build "$app_dir/app.phx" --prod --output "$bin_path" >/dev/null
    else
        printf 'Exécutable introuvable : %s\n' "$bin_path" >&2
        exit 1
    fi
fi
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/phoenix-openvpn"
mkdir -p "$state_dir"
chmod 0700 "$state_dir"
cp -f "$app_dir/README.md" "$state_dir/README.md"
cd "$state_dir"
exec "$bin_path"
