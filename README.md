# Anki Mapper
Remaps Bluetooth HID clicker buttons to custom keyboard shortcuts on Linux (`evdev` + `uinput`) per unique Bluetooth MAC (`device.uniq`), so each remote has its own independent shortcuts even across apps that do not natively support it.
## Purpose
- Turn cheap Bluetooth remote clickers into programmable shortcut controllers for study, browsing, terminal work, and desktop workflows.
- Isolate button mappings by MAC address (`uniq`) so multiple remotes can stay paired without colliding.
- Re-grab remotes automatically after BLE sleep/wake cycles and inject combos through a virtual keyboard (`Anki-Remapped-Virtual-Keyboard`).
## Compatible Devices
- Tested/targeted clickers: `omypott`, `fidopokk`, `bbsda`, and `stouchi-2` (including `Stouchi Keyboard` / BLE HID remotes).
- General compatibility: Any Bluetooth Low Energy (BLE), classic Bluetooth HID, or USB input device that exposes `EV_KEY` events via `/dev/input/event*` on Linux.
- Note: Multi-mode clickers can send different keycodes across keyboard, scroll/mouse, or game/iOS modes; map buttons while in the mode you intend to use.
## Dependencies
- Linux kernel with `uinput` support and `/dev/uinput` (`0660`, `root:input` via `/etc/tmpfiles.d/anki-uinput.conf`).
- Python 3 (`python3`) and the `evdev` library (`pip install evdev` or Fedora package `python3-evdev`).
- Bluetooth stack (`bluez` / `bluetoothctl`) and `systemd` (`systemctl`, `journalctl`, `systemd-tmpfiles`) plus `sudo` for system-level installation.
## Install & Configure
1. Pair your remote via Bluetooth and press a button to wake it.
2. Run `./install_anki_mapper.sh` to install `/usr/local/bin/anki-mapper`, set `/dev/uinput` permissions, and create/start `/etc/systemd/system/anki-mapper.service`.
3. Run `anki-mapper configure`, press a button on your remote, record each button, press `Enter`, and select or enter shortcuts.
4. Check `anki-mapper status` or `sudo journalctl -u anki-mapper.service -n 25 --no-pager`.
