#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BIN="/usr/local/bin/anki-mapper"
TMPFILES_CONF="/etc/tmpfiles.d/anki-uinput.conf"
UNIT_FILE="/etc/systemd/system/anki-mapper.service"
USER_HOME="${HOME:-/home/godmachine81}"
USER_CFG_DIR="$USER_HOME/.config/anki-mapper"
install -m 0755 "$SCRIPT_DIR/anki-mapper" "$TARGET_BIN"
mkdir -p "$USER_CFG_DIR"
if [ ! -f "$USER_CFG_DIR/mappings.json" ] && [ -f "$SCRIPT_DIR/config/mappings.example.json" ]; then
  cp "$SCRIPT_DIR/config/mappings.example.json" "$USER_CFG_DIR/mappings.json"
fi
echo 'z /dev/uinput 0660 root input -' | sudo tee "$TMPFILES_CONF" >/dev/null
sudo systemd-tmpfiles --create "$TMPFILES_CONF"
sudo tee "$UNIT_FILE" >/dev/null << UNIT
[Unit]
Description=Anki Bluetooth Remote Key Remapper Daemon
After=bluetooth.target systemd-udevd.service
[Service]
Type=simple
Environment=HOME=$USER_HOME
ExecStart=$TARGET_BIN daemon
Restart=on-failure
RestartSec=2
[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now anki-mapper.service
sudo systemctl is-active anki-mapper.service
