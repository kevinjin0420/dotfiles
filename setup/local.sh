#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dotfiles_dir="$(dirname "$script_dir")"
source "$script_dir/lib.sh"

user_home="$HOME"
family="$(os_family)"

case "$family" in
    Archlinux) sudo pacman -Sy --noconfirm --needed zsh fzf git git-delta curl neovim python3 rust clang cowsay sl ;;
    Debian)    sudo apt-get update && sudo apt-get install -y zsh fzf git git-delta curl neovim python3 rustc cargo clang-format clang-tidy cowsay sl ;;
    RedHat)    sudo dnf install -y zsh fzf git git-delta curl neovim python3 rust cargo clang-tools-extra cowsay sl ;;
    Darwin)    brew install zsh fzf git git-delta curl neovim python3 rust llvm cowsay sl ;;
esac

if [[ "$family" == "RedHat" ]] && rpm -q PackageKit-command-not-found >/dev/null 2>&1; then
    sudo dnf remove -y PackageKit-command-not-found
fi

zsh_path="$(which zsh)"
grep -qxF "$zsh_path" /etc/shells || echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null
sudo chsh -s "$zsh_path" "$USER"

setup_zsh_omz "$user_home"

"$script_dir/kitty.sh"

ensure_dir "$user_home/.local/bin"
symlink "$dotfiles_dir/scripts/git-set-author" "$user_home/.local/bin/git-set-author"

ensure_dir \
    "$user_home/.config/tmux" \
    "$user_home/.config/fastfetch" \
    "$user_home/.config/zathura" \
    "$user_home/Documents/wallpapers"

for f in "$dotfiles_dir"/wallpapers/*; do
    dest="$user_home/Documents/wallpapers/$(basename "$f")"
    [[ -e "$dest" ]] || cp "$f" "$dest"
done

if [[ "$family" != "Darwin" ]]; then
    if [[ -x /usr/local/STMicroelectronics/STM32Cube/STM32CubeMX/STM32CubeMX ]]; then
        symlink "$dotfiles_dir/local/share/applications/stm32cubemx.desktop" "$user_home/.local/share/applications/stm32cubemx.desktop"
    fi
    kbuildsycoca6 --noincremental 2>/dev/null || true
fi

if [[ -e "$user_home/.config/nvim" && ! -L "$user_home/.config/nvim" ]]; then
    rm -rf "$user_home/.config/nvim"
fi
symlink "$dotfiles_dir/config/nvim" "$user_home/.config/nvim"

if [[ "$family" == "Darwin" ]]; then
    cp "$dotfiles_dir"/fonts/*.ttf "$user_home/Library/Fonts/"
else
    sudo cp "$dotfiles_dir"/fonts/*.ttf /usr/share/fonts/
    sudo fc-cache -f
fi

declare -A dotfile_links=(
    ["dots/zshrc"]=".zshrc"
    ["dots/p10k.zsh"]=".p10k.zsh"
    ["dots/gitconfig"]=".gitconfig"
    ["dots/always_forget.md"]="always-forget.md"
    ["dots/clang-format"]=".clang-format"
    ["config/neocmakelsp/config.toml"]=".config/neocmakelsp/config.toml"
    ["config/tmux/tmux.conf"]=".config/tmux/tmux.conf"
    ["config/fastfetch/config.jsonc"]=".config/fastfetch/config.jsonc"
    ["config/fastfetch/kuromi.txt"]=".config/fastfetch/kuromi.txt"
    ["config/zathura/zathurarc"]=".config/zathura/zathurarc"
)
for src in "${!dotfile_links[@]}"; do
    symlink "$dotfiles_dir/$src" "$user_home/${dotfile_links[$src]}"
done

if [[ "$family" != "Darwin" ]]; then
    if getent group dialout >/dev/null; then
        sudo usermod -aG dialout "$USER"
    fi
    sudo "$dotfiles_dir/scripts/deploy_udev.sh"
fi
