# Anki Mapper (Beginner's Guide)
Anki Mapper lets you use Bluetooth remote clickers to send custom keyboard shortcuts on Linux (`evdev` + `uinput`) by matching each remote's unique Bluetooth MAC address (`device.uniq`).
## Purpose
- Turn Bluetooth clickers into programmable shortcut controllers for studying, browsing, terminal work, and desktop apps even when an app does not natively support those buttons.
- Keep separate button mappings per remote using its unique Bluetooth MAC address (`uniq`) so multiple remotes do not collide.
- Automatically re-attach remotes after Bluetooth sleep/wake cycles and send key combos through a virtual keyboard (`Anki-Remapped-Virtual-Keyboard`).
## Compatible Devices
- Targeted clickers: `omypott`, `fidopokk`, `bbsda`, and `stouchi-2` (including `Stouchi Keyboard` / BLE HID remotes).
- General compatibility: Any Bluetooth Low Energy (BLE), classic Bluetooth HID, or USB input device that sends `EV_KEY` events via `/dev/input/event*` on Linux.
- Tip: Multi-mode remotes can send different keycodes in keyboard, scroll/mouse, or game/iOS modes; configure each remote while in the mode you plan to use.
## Dependencies
- Linux kernel with `uinput` support and `/dev/uinput` (`0660`, `root:input` via `/etc/tmpfiles.d/anki-uinput.conf`).
- Python 3 (`python3`) and `evdev` (`pip install evdev` or Fedora package `python3-evdev`).
- Bluetooth stack (`bluez` / `bluetoothctl`), `systemd` (`systemctl`, `journalctl`, `systemd-tmpfiles`), and `sudo` for system-level install.
## Repository Files & Real System Paths
- `anki-mapper`: Main CLI and background daemon (`configure`, `status`, `daemon`).
- `install_anki_mapper.sh`: Installs `/usr/local/bin/anki-mapper`, writes `/etc/tmpfiles.d/anki-uinput.conf`, creates `/etc/systemd/system/anki-mapper.service`, and starts the service.
- `config/mappings.example.json`: Sample config; live button mappings live at `~/.config/anki-mapper/mappings.json` (gitignored).
## Persistence Across Reboots
- Keep `/etc/tmpfiles.d/anki-uinput.conf` in place (`z /dev/uinput 0660 root input -`) so `systemd-tmpfiles` reapplies `0660` permissions and `root:input` ownership on `/dev/uinput` across reboots.
- `/etc/systemd/system/anki-mapper.service` is enabled under `multi-user.target` so `/usr/local/bin/anki-mapper daemon` starts automatically at boot.
## Step-by-Step Setup for Beginners
1. Pair your Bluetooth remote in your Linux Bluetooth settings or `bluetoothctl`, then tap a button on the remote to wake it up.
2. Run `./install_anki_mapper.sh` from this repo folder and enter your `sudo` password when prompted.
3. Run `anki-mapper configure`, press a button on the remote so the wizard identifies it, optionally enter a nickname, press each button you want to map, press `Enter` on your keyboard when finished recording buttons, and pick or type a shortcut (such as `Ctrl+C` or `Alt+Tab`) for each button.
4. Run `anki-mapper status` to verify your saved mappings, and check `sudo journalctl -u anki-mapper.service -n 25 --no-pager` to confirm remotes attach cleanly.
