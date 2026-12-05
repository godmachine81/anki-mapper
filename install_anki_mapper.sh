#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="/usr/local/bin/anki-mapper"
CFG="$HOME/.config/anki-mapper"
sudo systemctl stop anki-mapper.service 2>/dev/null || true
if [ -e "$BIN" ]; then
  sudo chattr -i "$BIN" 2>/dev/null || true
  sudo rm -f "$BIN"
fi
sudo install -m 0755 "$DIR/anki-mapper" "$BIN"
mkdir -p "$CFG"
if [ ! -f "$CFG/mappings.json" ] && [ -f "$DIR/config/mappings.example.json" ]; then
  cp "$DIR/config/mappings.example.json" "$CFG/mappings.json"
fi
echo 'z /dev/uinput 0660 root input -' | sudo tee /etc/tmpfiles.d/anki-uinput.conf >/dev/null
sudo systemd-tmpfiles --create /etc/tmpfiles.d/anki-uinput.conf
sudo tee /etc/systemd/system/anki-mapper.service >/dev/null << UNIT
[Unit]
Description=Anki Bluetooth Remote Key Remapper Daemon
After=bluetooth.target systemd-udevd.service
[Service]
Type=simple
Environment=HOME=$HOME
ExecStart=$BIN daemon
Restart=on-failure
RestartSec=2
[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now anki-mapper.service
ls -la /dev/uinput
systemctl is-enabled anki-mapper.service
systemctl is-active anki-mapper.service
