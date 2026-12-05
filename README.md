# Anki Mapper (Beginner's Guide)
Anki Mapper lets you use Bluetooth remote clickers to send custom keyboard shortcuts on Linux (`evdev` + `uinput`) by matching each remote's unique Bluetooth MAC address (`device.uniq`).
## What It Does
- Turns Bluetooth clickers into shortcut remotes for studying, browsing, terminal work, and desktop apps—even when an app does not natively support those buttons.
- Keeps button mappings separate per remote using its unique Bluetooth MAC address (`uniq`) so multiple remotes do not clash.
- Re-attaches remotes automatically when they wake from Bluetooth sleep and sends shortcuts through a virtual keyboard (`Anki-Remapped-Virtual-Keyboard`).
## Compatible Devices
- Targeted remotes: `omypott`, `fidopokk`, `bbsda`, and `stouchi-2` (including `Stouchi Keyboard` / BLE HID remotes).
- General compatibility: Any Bluetooth Low Energy (BLE), classic Bluetooth HID, or USB input device that sends key events (`EV_KEY`) through `/dev/input/event*` on Linux.
- Tip: Some clickers switch modes (keyboard, scroll/mouse, or game/iOS). Map your buttons while the remote is in the exact mode you plan to use.
## What You Need
- Automatic check/install: `install_anki_mapper.sh` now checks for `python3`, `evdev` (`python3-evdev` / `pip`), and `bluetoothctl` (`bluez`), loads the `uinput` module (`/etc/modules-load.d/anki-uinput.conf`), and restarts `anki-mapper.service`.
- Linux kernel with `uinput` enabled and `/dev/uinput` permissions set (`0660`, `root:input`) via `/etc/tmpfiles.d/anki-uinput.conf`.
- Python 3 (`python3`) and `evdev` (`pip install evdev` or Fedora package `python3-evdev`).
- Bluetooth tools (`bluez` / `bluetoothctl`), `systemd` (`systemctl`, `journalctl`, `systemd-tmpfiles`), and `sudo` for installing system files.
## Commands & Syntax
- `anki-mapper service <start|stop|pause|unpause|restart|status>`: Easy way to manage the background service (`start` turns it on, `stop` turns it off, `pause` freezes it temporarily without losing state, `unpause` resumes it, `restart` reloads it after changes, and `status` shows its current state).
- `anki-mapper configure`: Interactive setup wizard. Wake your remote, run the command, press a button on that remote so it is identified, optionally enter a nickname (or press `Enter` to keep the default), press each button you want to remap one at a time, press `Enter` on your regular keyboard when done recording buttons, and pick or type a shortcut for each button.
- `anki-mapper status`: Prints your configured remotes, Bluetooth MAC / device identifiers, and mapped key bindings from `~/.config/anki-mapper/mappings.json`.
- `anki-mapper daemon`: Background watcher loop that monitors input devices, grabs matched remotes, re-attaches them after sleep/wake, and emits remapped key events through `uinput` (normally managed by `anki-mapper.service`).
- `anki-mapper --help` (or `-h`): Shows command usage and subcommands.
- Shortcut entry formats during `configure`: Pick a numbered preset, press the keys when prompted to capture a combo, or type a shortcut like `Ctrl+C`, `Ctrl+Shift+S`, `Alt+Tab`, `Space`, or a single key name.
- Service & log commands:
  - `systemctl is-active anki-mapper.service` (checks if the background service is running)
  - `systemctl is-enabled anki-mapper.service` (checks if it starts on boot)
  - `sudo systemctl restart anki-mapper.service` (restarts the service after config or script updates)
  - `sudo journalctl -u anki-mapper.service -n 25 --no-pager` (shows recent service logs and device attach messages)
## Files in This Repository
- `anki-mapper`: Main CLI and background daemon (`configure`, `status`, `daemon`).
- `install_anki_mapper.sh`: Stops the service if running, installs `/usr/local/bin/anki-mapper` with `sudo`, sets `/dev/uinput` rules in `/etc/tmpfiles.d/anki-uinput.conf`, writes `/etc/systemd/system/anki-mapper.service`, and starts the service.
- `config/mappings.example.json`: Sample mapping file; your live mappings live in `~/.config/anki-mapper/mappings.json` (ignored by Git).
## Staying Active After Reboots
- `/etc/tmpfiles.d/anki-uinput.conf` (`z /dev/uinput 0660 root input -`) stays in place so `systemd-tmpfiles` reapplies `/dev/uinput` permissions (`0660`, `root:input`) on every boot.
- `/etc/systemd/system/anki-mapper.service` is enabled under `multi-user.target` so `/usr/local/bin/anki-mapper daemon` starts automatically at boot.
## Step-by-Step Setup
1. Pair your remote in Linux Bluetooth settings or `bluetoothctl`, then tap a button on the remote so it wakes up.
2. Run `./install_anki_mapper.sh` from this repository folder and enter your `sudo` password when asked.
3. Run `anki-mapper configure`, press a button on your remote so the wizard identifies it, optionally enter a nickname, press each button you want to map, press `Enter` on your keyboard when done recording buttons, and pick or type a shortcut (such as `Ctrl+C` or `Alt+Tab`) for each button.
4. Check `anki-mapper status` and run `sudo journalctl -u anki-mapper.service -n 25 --no-pager` to verify the service is healthy.
## Safe Checks & Interactive Prompts in install_anki_mapper.sh (Beginner Guide)
- **Why this helps beginners:** If you already have `anki-mapper`, saved button mappings (`~/.config/anki-mapper/mappings.json`), or system files in place, the installer tells you what it found instead of silently overwriting your setup.
- **What each prompt choice means:**
  - `k` (**keep / skip**): Leaves your current file, config, or system setting alone and moves on (safest default if everything already works).
  - `r` (**replace / update**): Installs the newer file or reapplies system settings (and backs up an existing `mappings.json` to `/tmp` first).
  - `a` (**abort**): Stops the installer right away before making any changes.
  - `alt` (**alternative path**): Lets you put the binary or config in another folder you choose instead of the default path.
- **Everyday service & status examples:**
  - Run `anki-mapper status` to see both your saved remotes and whether `anki-mapper.service` is active, paused (`freezer`), or enabled on boot.
  - Run `anki-mapper service pause` when you want a quick break from remapping, `anki-mapper service unpause` to pick right back up, or `anki-mapper service restart` after editing settings.
