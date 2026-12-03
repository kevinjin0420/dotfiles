#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/lib.sh"

# No v6.2 tag yet; EIM maps "release-vX.Y" to the release/vX.Y branch.
idf_version="release-v6.2"
idf_targets="esp32s3"
eim_url="https://dl.espressif.com/dl/eim"

# EIM only installs prerequisites on Windows, so the build deps stay here.
case "$(os_family)" in
    RedHat)
        # python3-devel because pip builds tree_sitter from source when the system python is newer than its wheels
        sudo dnf install -y git wget flex bison gperf python3 python3-devel cmake ninja-build ccache dfu-util libusbx
        sudo rpm --import "$eim_url/eim.asc"
        sudo curl -fsSL "$eim_url/rpm/eim.repo" -o /etc/yum.repos.d/espressif-eim.repo
        sudo dnf install -y eim-cli
        ;;
    Debian)
        sudo install -m 0755 -d /etc/apt/keyrings
        sudo curl -fsSL "$eim_url/eim.gpg" -o /etc/apt/keyrings/eim.gpg
        sudo chmod 0644 /etc/apt/keyrings/eim.gpg
        sudo curl -fsSL "$eim_url/eim.sources" -o /etc/apt/sources.list.d/espressif.sources
        sudo apt-get update
        sudo apt-get install -y git wget flex bison gperf python3 python3-dev python3-pip python3-venv cmake ninja-build ccache libffi-dev libssl-dev dfu-util libusb-1.0-0 eim-cli
        ;;
    Archlinux)
        if ! grep -q '^\[eim\]' /etc/pacman.conf; then
            curl -fsSL "$eim_url/eim.asc" | sudo pacman-key --add -
            sudo pacman-key --lsign-key 06E9A6C0325E124198C685F18B1F38BDC9383E1D
            printf '\n[eim]\nSigLevel = Required DatabaseOptional TrustAll\nServer = %s/pacman/$arch\n' "$eim_url" | sudo tee -a /etc/pacman.conf >/dev/null
        fi
        sudo pacman -Syu --noconfirm --needed gcc git make flex bison gperf python cmake ninja ccache dfu-util libusb eim-cli
        ;;
    Darwin)
        brew tap espressif/eim
        brew install cmake ninja dfu-util ccache python3 eim
        ;;
esac

EIM_DO_NOT_TRACK=1 eim install -i "$idf_version" -t "$idf_targets"
