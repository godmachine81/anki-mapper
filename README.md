# Anki Mapper (Beginner's Guide)
Anki Mapper lets you use Bluetooth remote clickers to send custom keyboard shortcuts on Linux (`evdev` + `uinput`) by matching each remote's unique Bluetooth MAC address (`device.uniq`).
## What It Does (Purpose)
- Turns Bluetooth clickers into shortcut remotes for studying, browsing, terminal work, and desktop apps—even when an app does not natively support those buttons.
- Keeps button mappings separate per remote using its unique Bluetooth MAC address (`uniq`) so multiple remotes do not clash.
- Re-attaches remotes automatically when they wake from Bluetooth sleep and sends shortcuts through a virtual keyboard (`Anki-Remapped-Virtual-Keyboard`).
## Compatible Devices
- Targeted remotes: `omypott`, `fidopokk`, `bbsda`, and `stouchi-2` (including `Stouchi Keyboard` / BLE HID remotes).
- General compatibility: Any Bluetooth Low Energy (BLE), classic Bluetooth HID, or USB input device that sends key events (`EV_KEY`) through `/dev/input/event*` on Linux.
- Tip: Some clickers switch modes (keyboard, scroll/mouse, or game/iOS). Map your buttons while the remote is in the exact mode you plan to use.
## What You Need (Dependencies)
- Linux kernel with `uinput` enabled and `/dev/uinput` permissions set (`0660`, `root:input`) via `/etc/tmpfiles.d/anki-uinput.conf`.
- Python 3 (`python3`) and the `evdev` package (`pip install evdev` or Fedora package `python3-evdev`).
- Bluetooth tools (`bluez` / `bluetoothctl`), `systemd` (`systemctl`, `journalctl`, `systemd-tmpfiles`), and `sudo` access for installing system files.
## Files in This Repository
- `anki-mapper`: Main CLI and background daemon (`configure`, `status`, `daemon`).
- `install_anki_mapper.sh`: Stops the service if running, installs `/usr/local/bin/anki-mapper` with `sudo`, sets `/dev/uinput` rules in `/etc/tmpfiles.d/anki-uinput.conf`, writes `/etc/systemd/system/anki-mapper.service`, and starts the service.
- `config/mappings.example.json`: Sample mapping file; your live mappings live in `~/.config/anki-mapper/mappings.json` (ignored by Git).
## Staying Active After Reboots
- `/etc/tmpfiles.d/anki-uinput.conf` (`z /dev/uinput 0660 root input -`) stays in place so `systemd-tmpfiles` reapplies `/dev/uinput` permissions (`0660`, `root:input`) on every boot.
- `/etc/systemd/system/anki-mapper.service` is enabled under `multi-user.target` so `/usr/local/bin/anki-mapper daemon` starts automatically at boot.
## Step-by-Step Setup for Beginners
1. Pair your remote in Linux Bluetooth settings or `bluetoothctl`, then tap a button on the remote so it wakes up.
2. Run `./install_anki_mapper.sh` from this repository folder and enter your `sudo` password when asked.
3. Run `anki-mapper configure`, press a button on your remote so the wizard identifies it, optionally enter a nickname, press each button you want to map, press `Enter` on your keyboard when done recording buttons, and pick or type a shortcut (such as `Ctrl+C` or `Alt+Tab`) for each button.
4. Check `anki-mapper status` and run `sudo journalctl -u anki-mapper.service -n 25 --no-pager` to verify the service is healthy.
