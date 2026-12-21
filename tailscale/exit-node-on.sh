#!/usr/bin/bash
set -euo pipefail

tailscale set --exit-node="${1:-t480-fedora}"
