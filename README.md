# Anki Mapper
Kernel-level Bluetooth HID key remapper for Linux (`evdev` + `uinput`) for `omypott`, `fidopokk`, `bbsda`, and `stouchi-2` remotes by Bluetooth MAC address (`device.uniq`).
## Repository Layout
- `anki-mapper`: CLI wizard (`configure`, `status`) and hot-plug remapping `daemon`.
- `install_anki_mapper.sh`: Installs `/usr/local/bin/anki-mapper`, writes `/etc/tmpfiles.d/anki-uinput.conf`, creates `/etc/systemd/system/anki-mapper.service`, and enables/starts the service.
- `config/mappings.example.json`: Sample mapping layout; live config lives at `~/.config/anki-mapper/mappings.json` (gitignored).
## Quick Install & Service Creation on Fedora
1. Run the installer to install `/usr/local/bin/anki-mapper`, configure `/dev/uinput` via `/etc/tmpfiles.d/anki-uinput.conf`, and write + start `/etc/systemd/system/anki-mapper.service`:
   `./install_anki_mapper.sh`
2. Configure each remote after waking it via Bluetooth:
   `anki-mapper configure && anki-mapper status`
3. Check service status and logs:
   `sudo systemctl status anki-mapper.service --no-pager -l && sudo journalctl -u anki-mapper.service -n 20 --no-pager`
