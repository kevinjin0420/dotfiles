#!/bin/bash
set -euo pipefail

if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "laptop_server.sh is not applicable on macOS" >&2
    exit 0
fi

# Rides out a power cut on battery, shuts down cleanly when it runs out, and boots again when power returns.

if command -v kwriteconfig6 >/dev/null; then
    kwriteconfig6 --file powerdevilrc --group Battery --group SuspendAndShutdown --key AutoSuspendAction 0
    kwriteconfig6 --file powerdevilrc --group LowBattery --group SuspendAndShutdown --key AutoSuspendAction 0
    kwriteconfig6 --file powerdevilrc --group BatteryManagement --key BatteryCriticalAction 8
    busctl --user call org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement org.kde.Solid.PowerManagement reparseConfiguration 2>/dev/null ||
        echo "no plasma session, power settings apply at next login"
fi

# UPower acts on its own at critical battery when nobody is logged in.
if [[ -f /etc/UPower/UPower.conf ]]; then
    sudo sed -i 's/^#\?CriticalPowerAction=.*/CriticalPowerAction=PowerOff/' /etc/UPower/UPower.conf
    sudo systemctl restart upower
fi

ac_attach="/sys/class/firmware-attributes/thinklmi/attributes/OnByAcAttach/current_value"
if [[ -e "$ac_attach" ]]; then
    echo Enable | sudo tee "$ac_attach" >/dev/null
    echo "OnByAcAttach=$(sudo cat "$ac_attach")"
else
    echo "turn on power on with AC attach (or restore on AC power loss) in the BIOS"
fi
