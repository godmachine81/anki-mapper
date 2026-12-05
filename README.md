# anki-mapper

`anki-mapper` is a Bluetooth HID input remapper for Linux built on `evdev` and `uinput`. It matches paired Bluetooth remotes by hardware address (`device.uniq`) and emits mapped key events through a virtual input device so remotes work reliably in Anki and other applications.

## Supported Hardware

Tested and targeted Bluetooth clicker models include:

* omypott
* fidopokk
* bbsda
* stouchi-2

Other Bluetooth input devices that emit standard `EV_KEY` events over Linux `evdev` may also work, provided the device is in a mode that sends key events rather than only mouse or scroll events.

## System Requirements and Dependencies

* Linux kernel with `uinput` support and `systemd`
* BlueZ for Bluetooth pairing and connection management
* Python 3 and the `evdev` module (`python3-evdev` via `dnf`, with `uv` and `pip` fallbacks handled by the installer if `evdev` is not already installed)

## Filesystem Layout

* User mapping configuration: `~/.config/anki-mapper/mappings.json`
* Kernel module load rule: `/etc/modules-load.d/anki-uinput.conf`
* Device node permissions rule: `/etc/tmpfiles.d/anki-uinput.conf` (`0660`, `root:input`)
* Background service: `anki-mapper.service`

## Installation

Run `install_anki_mapper.sh` from the repository directory:

```bash
./install_anki_mapper.sh
```

The installer checks for existing packages, pulls repository updates via `git pull` (with a `curl` fallback when needed), installs `evdev` if missing (`dnf` first, then `uv`, then `pip`), and prompts before replacing existing files so working configurations in `~/.config/anki-mapper/mappings.json` are not overwritten without confirmation.

## Usage

Configure button mappings for a paired remote:

```bash
anki-mapper configure
```

Check service state and configured remotes:

```bash
anki-mapper status
```

Run the input daemon directly in the foreground:

```bash
anki-mapper daemon
```

Manage the `systemd` service:

```bash
anki-mapper service start
anki-mapper service stop
anki-mapper service pause
anki-mapper service unpause
anki-mapper service restart
anki-mapper service status
```

## Behavior and Troubleshooting

Once a remote is paired in Bluetooth, awake, and mapped with `anki-mapper configure`, `anki-mapper.service` handles remapping automatically across reboots.

Remapping still depends on normal OS and hardware conditions:

* **Remote mode:** Switch the clicker into a key-emitting mode before mapping buttons; modes that only send pointer or scroll events do not map as standard keys.
* **Bluetooth state:** If a remote sleeps, disconnects, or fails to re-pair in BlueZ, events cannot be read until the connection is active.
* **Permissions and security policies:** `/dev/uinput` must be loadable and accessible (`0660`, `root:input`). SELinux normally operates in `Enforcing` mode without changes; check `journalctl -u anki-mapper.service` and audit logs if access is denied.

### Basic Checks

1. Verify the remote is awake and connected in Bluetooth.
2. Run `anki-mapper status` to confirm the service is active and the device address is present.
3. Inspect recent logs if keys do not register:

```bash
sudo journalctl -u anki-mapper.service -n 25 --no-pager
```

## Distro Packaging

Packaging templates are provided under `packaging/` alongside a standard `Makefile` (`make install` / `make uninstall`) that installs files non-interactively without network calls or changes to user home directories:

* **Fedora:** `packaging/fedora/anki-mapper.spec`
* **Debian / Ubuntu:** `packaging/debian/control` and `packaging/debian/rules`
* **Gentoo:** `packaging/gentoo/anki-mapper-0.1.0.ebuild`
* **Slackware:** `packaging/slackware/anki-mapper.SlackBuild` and `packaging/slackware/slack-desc`

Example local staged install into a temporary directory:

```bash
make install DESTDIR=/tmp/anki-mapper-pkg PREFIX=/usr
```
