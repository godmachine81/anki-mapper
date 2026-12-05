# Anki Mapper (Beginner Guide)
Remap Bluetooth remotes (`omypott`, `fidopokk`, `bbsda`, `stouchi-2`) to custom shortcuts by MAC address (`device.uniq`) using `evdev` + `uinput`.
## Files
- `anki-mapper`: Setup wizard (`configure`), status view (`status`), and background `daemon`.
- `install_anki_mapper.sh`: Installs `/usr/local/bin/anki-mapper`, sets `/dev/uinput` permissions via `/etc/tmpfiles.d/anki-uinput.conf`, writes `/etc/systemd/system/anki-mapper.service`, and starts it.
- `config/mappings.example.json`: Example config; live file is `~/.config/anki-mapper/mappings.json` (gitignored).
## Install & Configure
1. Pair your remote via Bluetooth and press a button to wake it.
2. Run `./install_anki_mapper.sh` (uses `sudo` for `/usr/local/bin`, `/etc/tmpfiles.d`, and `/etc/systemd/system`).
3. Run `anki-mapper configure`, press a button on your remote, record each button, press `Enter`, and choose shortcuts.
4. Check `anki-mapper status` or `sudo journalctl -u anki-mapper.service -n 25 --no-pager`.
