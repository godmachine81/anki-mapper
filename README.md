# Anki Mapper
Remaps Bluetooth HID clicker buttons to custom keyboard shortcuts on Linux (`evdev` + `uinput`) per unique Bluetooth MAC (`device.uniq`).
## Persistence Across Reboots
- `/etc/tmpfiles.d/anki-uinput.conf` stays in place so `systemd-tmpfiles` reapplies `0660` permissions and `root:input` ownership on `/dev/uinput` across reboots.
- `/etc/systemd/system/anki-mapper.service` is enabled under `multi-user.target` so `/usr/local/bin/anki-mapper daemon` starts automatically at boot.
## Install & Configure
1. Pair your remote via Bluetooth and press a button to wake it.
2. Run `./install_anki_mapper.sh` to install `/usr/local/bin/anki-mapper`, configure `/etc/tmpfiles.d/anki-uinput.conf`, and enable/start `/etc/systemd/system/anki-mapper.service`.
3. Run `anki-mapper configure`, press a button on your remote, record each button, press `Enter`, and choose shortcuts.
4. Check `anki-mapper status` or `sudo journalctl -u anki-mapper.service -n 25 --no-pager`.
