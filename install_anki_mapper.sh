#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="/usr/local/bin/anki-mapper"
CFG="$HOME/.config/anki-mapper"
echo "[*] Checking system and Python dependencies..."
command -v python3 >/dev/null 2>&1 || {
  command -v dnf >/dev/null 2>&1 && sudo dnf install -y python3 || true
}
if ! python3 -c "import evdev" >/dev/null 2>&1; then
  echo "[*] Installing evdev for Python 3..."
  if command -v dnf >/dev/null 2>&1 && sudo dnf install -y python3-evdev 2>/dev/null; then
    echo "[+] Installed python3-evdev via dnf."
  elif command -v uv >/dev/null 2>&1; then
    uv pip install --system --break-system-packages evdev 2>/dev/null || uv pip install evdev
  elif command -v python3 >/dev/null 2>&1 && python3 -m pip --version >/dev/null 2>&1; then
    python3 -m pip install --user --break-system-packages evdev 2>/dev/null || sudo python3 -m pip install evdev
  else
    echo "[!] Could not auto-install evdev; install python3-evdev or uv/pip manually."
  fi
fi
if ! command -v bluetoothctl >/dev/null 2>&1 && command -v dnf >/dev/null 2>&1; then
  echo "[*] Installing bluez tools..."
  sudo dnf install -y bluez || true
fi
sudo modprobe uinput 2>/dev/null || true
echo 'uinput' | sudo tee /etc/modules-load.d/anki-uinput.conf >/dev/null
echo 'z /dev/uinput 0660 root input -' | sudo tee /etc/tmpfiles.d/anki-uinput.conf >/dev/null
sudo systemd-tmpfiles --create /etc/tmpfiles.d/anki-uinput.conf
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
sudo systemctl enable anki-mapper.service
sudo systemctl restart anki-mapper.service
ls -la /dev/uinput
systemctl is-enabled anki-mapper.service
systemctl is-active anki-mapper.service
