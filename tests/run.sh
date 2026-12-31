#!/usr/bin/env bash
set -euo pipefail
repo_dir=$(cd "$(dirname "$0")/.." && pwd)
case_dir=$(mktemp -d)
trap 'rm -rf "$case_dir"' EXIT
mkdir -p "$case_dir/bin"
mkdir -p "$case_dir/Downloads"
cat > "$case_dir/bin/openvpn3" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
command_name=${1:-}
shift || true
case "$command_name" in
  configs-list)
    if [[ -f mock-profile ]]; then cat mock-profile; fi
    ;;
  config-import)
    while (($#)); do
      if [[ $1 == --name ]]; then shift; printf '%s' "$1" > mock-profile; break; fi
      shift
    done
    ;;
  session-start)
    test -f mock-profile
    printf '%s' 'Client connected' > mock-session
    ;;
  sessions-list)
    if [[ -f mock-session ]]; then
      printf 'Config name: %s\nStatus: Connection, %s\n' "$(cat mock-profile)" "$(cat mock-session)"
    fi
    ;;
  session-manage)
    for arg in "$@"; do
      case "$arg" in
        --pause) printf '%s' 'Paused' > mock-session ;;
        --resume) printf '%s' 'Client connected' > mock-session ;;
        --disconnect) rm -f mock-session ;;
      esac
    done
    ;;
  *) exit 2 ;;
esac
MOCK
chmod +x "$case_dir/bin/openvpn3"
cat > "$case_dir/bin/zenity" <<'MOCK'
#!/usr/bin/env bash
case "${1:-}" in
  --file-selection|--entry) printf 'sample.ovpn\n' ;;
  --question|--text-info) exit 0 ;;
  *) exit 2 ;;
esac
MOCK
cat > "$case_dir/bin/nmcli" <<'MOCK'
#!/usr/bin/env bash
if [[ ${1:-} == networking ]]; then
  case "${2:-}" in
    off) printf disabled > mock-network ;;
    on) printf enabled > mock-network ;;
    '') cat mock-network ;;
  esac
  exit 0
fi
if [[ ${1:-} == -g ]]; then printf 'full\n'; exit 0; fi
exit 2
MOCK
cat > "$case_dir/bin/ip" <<'MOCK'
#!/usr/bin/env bash
if [[ ${1:-} == -6 ]]; then exit 1; fi
printf '1.1.1.1 via 10.0.0.1 dev tun0 src 10.0.0.2\n'
MOCK
chmod +x "$case_dir/bin/zenity" "$case_dir/bin/nmcli" "$case_dir/bin/ip"
printf enabled > "$case_dir/mock-network"
printf '%s\n' 'client' 'remote vpn.example.invalid 1194' > "$case_dir/sample.ovpn"
cp "$case_dir/sample.ovpn" "$case_dir/Downloads/sample.ovpn"
phxc --check "$repo_dir/tests/backend_test.phx" >/dev/null
phxc "$repo_dir/tests/backend_test.phx" "$case_dir/backend_test" >/dev/null
(cd "$case_dir" && HOME="$case_dir" PATH="$case_dir/bin:$PATH" phxc run backend_test) > "$case_dir/result.log"
if ! grep -q '^PASS backend$' "$case_dir/result.log"; then cat "$case_dir/result.log"; exit 1; fi
printf 'PASS backend mock\n'
