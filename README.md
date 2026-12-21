# dotfiles

This is my personal dotfiles repository, supporting:

- macOS
- Arch
- Debian/Ubuntu
- Fedora

basically the operating systems I use

## Bootstrap

for a freshly installed OS:

- install git
- clone this repo
- run `./scripts/local.sh` to start

OR, bootstrap script:

```sh
curl -fsSL https://dotfiles.kevinjin.dev | bash
```

then, run scripts as needed:

```sh
./scripts/<script.sh>
```

---

## Entry points

### `local.sh`

Main setup

- Installs packages
  - zsh
  - fzf
  - git
  - curl
  - kitty
  - tmux
- zsh default shell
- omz + plugins:
  - autosuggestions
  - syntax-highlighting
  - powerlevel10k
- lazyvim setup
- font suite (JetBrains Mono NL NF)
- symlink dotfiles
- udev rules

### `headless.sh`

`local.sh` but no kitty, meant for raspis, etc.

- latest stable nvim + tree-sitter CLI in `~/.local` (arm64/x86_64, 64-bit OS only)
- symlinks this repo's nvim config and restores plugins from `lazy-lock.json`

### `caen.sh`

umich caen, headless AND no sudo

## Other scripts

`bootstrap.sh` runs `kde.sh` and `macos.sh` when they apply, the rest are opt-in

### `kde.sh`

KDE Plasma config

- kwin settings
- installs desktop-status-bar

because this uses kwriteconfig6, only plasma 6 is supoported (which is perfectly reasonable)

### `macos.sh`

this is a mess, will clean up later (need to use this piece of shit DE for work)

### `rime.sh`

simplified chinese input method on kde

### `agent.sh`

tries to make claude more usable

- symlinks `claude/*` into `~/.claude`
- symlinks the opencode config, which points at the local llama-server on `127.0.0.1:8090`

### `esp-idf.sh`

ESP-IDF for ESP32 firmware, opt-in

- installs build deps per OS, since EIM only installs prerequisites on Windows
- adds Espressif's signed [EIM](https://docs.espressif.com/projects/idf-im-ui/en/latest/) package repo and installs `eim-cli`
  - dnf, apt, pacman, or brew depending on OS
- runs `eim install -i release-v6.2 -t esp32s3`
  - ESP-IDF, the toolchain, and the python env all go under `~/.espressif`
  - telemetry off via `EIM_DO_NOT_TRACK`

run `get_idf` in a shell to put `idf.py` and the toolchain on PATH, or `eim shell` for a subshell

### `tailscale.sh`

tailscale, opt-in

- official install script on linux, which also enables `tailscaled`
- `tailscale-app` cask on macOS, log in from the app
- logs in on first run only
- `--operator` so `tailscale` works without sudo
- asks whether to `--accept-routes`, since linux ignores routes other machines share without it
  - yes for machines that travel
  - no for machines on the home LAN, whose replies to LAN peers would otherwise leave through Tailscale and be dropped

### `envycontrol.sh`

installs [envycontrol](https://github.com/bayasdev/envycontrol) for Nvidia Optimus GPU switching, Fedora only for now
installs [optimus-gpu-switcher](https://github.com/enielrodriguez/optimus-gpu-switcher) plasma widget if KDE

mode switching: `envycontrol -s <integrated|hybrid|nvidia>`

---

## udev rules

Tracked in `udev/rules.d/` and symlinked into `/etc/udev/rules.d/` by `local.sh` on Linux.

| File                      | Device                                     |
| ------------------------- | ------------------------------------------ |
| `49-stlinkv1.rules`       | STM32VL discovery (ST-Link v1)             |
| `49-stlinkv2-1.rules`     | STM32 Nucleo (ST-Link v2-1)                |
| `49-stlinkv2.rules`       | STM32 discovery (ST-Link v2)               |
| `49-stlinkv3.rules`       | ST-Link v3                                 |
| `50-programmer_usb.rules` | FTDI FT2232 programmer, custom vendor 33aa |
| `50-stm32_dfu.rules`      | STM32 DFU mode                             |
| `52-digilent-usb.rules`   | Digilent FPGA/USB                          |
| `99-jlink.rules`          | SEGGER J-Link + CMSIS-DAP                  |
| `99-SaleaeLogic.rules`    | Saleae Logic analyzers                     |
