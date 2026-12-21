#!/usr/bin/bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/lib.sh"

if [[ "$(os_family)" == Darwin ]]; then
    brew install --cask tailscale-app
    echo "open Tailscale from Applications to log in"
    exit 0
fi

# The official installer picks the repo per distro and enables tailscaled.
command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh

# Re-running `up` on a logged-in node fails unless every earlier flag is repeated, so only log in once.
tailscale status >/dev/null 2>&1 || sudo tailscale up
# A machine on the routed LAN must not accept routes, or its replies to LAN peers leave through Tailscale and are dropped.
read -rp "Accept routes other machines share (no for machines on the home LAN)? [Y/n] " ans
case "$ans" in
[nN]*) accept_routes=false ;;
*) accept_routes=true ;;
esac
sudo tailscale set --operator="$USER" --accept-routes="$accept_routes"
