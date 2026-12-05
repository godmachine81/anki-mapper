# Anki Mapper (Beginner's Guide)
Anki Mapper lets you use Bluetooth remote clickers to send custom keyboard shortcuts on Linux (evdev + uinput) by matching each remote's unique Bluetooth MAC address (device.uniq).
## What It Does (Purpose)
- Turns Bluetooth clickers into shortcut remotes for studying, browsing, terminal work, and desktop apps—even when an app does not natively support those buttons.
- Keeps button mappings separate per remote using its unique Bluetooth MAC address (uniq) so multiple remotes do not clash.
- Re-attaches remotes automatically when they wake from Bluetooth sleep and sends shortcuts through a virtual keyboard (Anki-Remapped-Virtual-Keyboard).
## Compatible Devices
- Targeted remotes: omypott, fidopokk, bbsda, and stouchi-2 (including Stouchi Keyboard / BLE HID remotes).
- General compatibility: Any Bluetooth Low Energy (BLE), classic Bluetooth HID, or USB input device that sends key events (EV_KEY) through /dev/input/event* on Linux.
- Tip: Some clickers switch modes (keyboard, scroll/mouse, or game/iOS). Map your buttons while the remote is in the exact mode you plan to use.
## What You Need (Dependencies)
- Linux kernel with uinput enabled and /dev/uinput permissions set (0660, root:input) via /etc/tmpfiles.d/anki-uinput.conf.
- Python 3 (python3) and the evdev package (pip install evdev or Fedora package python3-evdev).
- Bluetooth tools (bluez / bluetoothctl), systemd (systemctl, journalctl, systemd-tmpfiles), and sudo access for installing system files.
## Full CLI Commands & Syntax
- anki-mapper configure: Starts the interactive setup wizard. Wake your remote by pressing a button, run the command, press a button on that remote so it is identified, optionally enter a nickname (or press Enter to keep the default), press each button you want to remap one at a time, press Enter on your regular keyboard when done recording buttons, and pick or type a shortcut for each recorded button.
- anki-mapper status: Prints your configured remotes, Bluetooth MAC / device identifiers, and mapped key bindings stored in ~/.config/anki-mapper/mappings.json.
- anki-mapper daemon: Runs the background watcher loop that monitors input devices, grabs matched remotes, re-attaches them after sleep/wake, and emits remapped key events through uinput (normally managed automatically by anki-mapper.service).
- anki-mapper --help (or -h): Displays CLI usage and available arguments directly from the binary.
- Shortcut syntax during configure: Choose a numbered preset when shown, capture a key combination by pressing the keys when prompted, or type a shortcut string such as Ctrl+C, Ctrl+Shift+S, Alt+Tab, Space, or a single key name.
- Service & log inspection commands:
  - systemctl is-active anki-mapper.service (shows whether the background daemon is running)
  - systemctl is-enabled anki-mapper.service (shows whether it starts automatically at boot)
  - sudo systemctl restart anki-mapper.service (restarts the service after config or script changes)
  - sudo journalctl -u anki-mapper.service -n 25 --no-pager (shows recent service logs and device attach messages)
### Detected CLI & Argument Lines in anki-mapper
```text
L207: print("\nPress ANY button on the Anki remote you want to configure (auto-detecting)...")
L316: def run_daemon():
L318: configured_devices = cfg.get("devices", {})
L319: if not configured_devices:
L320: print("[!] No remotes configured yet. Run 'anki-mapper configure' first.")
L327: print("[*] Anki Mapper daemon started. Monitoring Bluetooth/USB remotes...")
L349: if dev_id in configured_devices:
L352: alias = configured_devices[dev_id].get("alias", dev.name)
L367: mappings = configured_devices[dev_id].get("mappings", {})
L389: print("\n[*] Stopping Anki Mapper daemon...")
L400: def show_status():
L404: print("No remotes configured yet.")
L415: sub.add_parser("configure", help="Interactively detect a remote, record buttons, and map shortcuts")
L416: sub.add_parser("daemon", help="Run the background remapping daemon (hot-plug aware)")
L417: sub.add_parser("status", help="Show current mappings for all configured remotes")
L420: if args.cmd == "configure":
L422: elif args.cmd == "daemon":
L423: run_daemon()
L424: elif args.cmd == "status":
L425: show_status()
```
### Installed --help Output
```text
usage: anki-mapper [-h] {configure,daemon,status} ...

Interactive Bluetooth/USB Anki Remote Remapper for Fedora

positional arguments:
  {configure,daemon,status}
    configure           Interactively detect a remote, record buttons, and map
                        shortcuts
    daemon              Run the background remapping daemon (hot-plug aware)
    status              Show current mappings for all configured remotes

options:
  -h, --help            show this help message and exit
```
## Files in This Repository
- anki-mapper: Main CLI and background daemon (configure, status, daemon).
- install_anki_mapper.sh: Stops the service if running, installs /usr/local/bin/anki-mapper with sudo, sets /dev/uinput rules in /etc/tmpfiles.d/anki-uinput.conf, writes /etc/systemd/system/anki-mapper.service, and starts the service.
- config/mappings.example.json: Sample mapping file; your live mappings live in ~/.config/anki-mapper/mappings.json (ignored by Git).
## Staying Active After Reboots
- /etc/tmpfiles.d/anki-uinput.conf (z /dev/uinput 0660 root input -) stays in place so systemd-tmpfiles reapplies /dev/uinput permissions (0660, root:input) on every boot.
- /etc/systemd/system/anki-mapper.service is enabled under multi-user.target so /usr/local/bin/anki-mapper daemon starts automatically at boot.
## Step-by-Step Setup for Beginners
1. Pair your remote in Linux Bluetooth settings or bluetoothctl, then tap a button on the remote so it wakes up.
2. Run ./install_anki_mapper.sh from this repository folder and enter your sudo password when asked.
3. Run anki-mapper configure, press a button on your remote so the wizard identifies it, optionally enter a nickname, press each button you want to map, press Enter on your keyboard when done recording buttons, and pick or type a shortcut (such as Ctrl+C or Alt+Tab) for each button.
4. Check anki-mapper status and run sudo journalctl -u anki-mapper.service -n 25 --no-pager to verify the service is healthy.
