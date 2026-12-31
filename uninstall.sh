#!/usr/bin/env bash
set -euo pipefail
if [[ $# -gt 1 || ( $# -eq 1 && $1 != --purge ) ]]; then
    printf 'Usage: %s [--purge]\n' "$0" >&2
    exit 2
fi
rm -f "$HOME/.local/bin/phoenix-openvpn"
rm -f "${XDG_DATA_HOME:-$HOME/.local/share}/applications/phoenix-openvpn.desktop"
rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/phoenix-openvpn"
if [[ ${1:-} == --purge ]]; then
    rm -rf "${XDG_STATE_HOME:-$HOME/.local/state}/phoenix-openvpn"
    printf 'Phoenix OpenVPN et ses donnees locales supprimes.\n'
else
    printf 'Phoenix OpenVPN desinstalle. Donnees locales conservees dans %s\n' "${XDG_STATE_HOME:-$HOME/.local/state}/phoenix-openvpn"
fi
