# Anki Mapper
Kernel-level Bluetooth HID key remapper for Linux (`evdev` + `uinput`) for `omypott`, `fidopokk`, `bbsda`, and `stouchi-2` remotes by Bluetooth MAC (`device.uniq`).
## Setup on Fedora
1. Set `/dev/uinput` permissions: `echo 'z /dev/uinput 0660 root input -' | sudo tee /etc/tmpfiles.d/anki-uinput.conf >/dev/null && sudo systemd-tmpfiles --create /etc/tmpfiles.d/anki-uinput.conf`
2. Install binary: `sudo install -m 0755 anki-mapper /usr/local/bin/anki-mapper`
3. Configure remotes: `anki-mapper configure && anki-mapper status`
4. Enable service: `sudo systemctl daemon-reload && sudo systemctl enable --now anki-mapper.service`
