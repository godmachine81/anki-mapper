PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
DATADIR ?= $(PREFIX)/share/anki-mapper
SYSTEMDDIR ?= /usr/lib/systemd/system
TMPFILESDIR ?= /usr/lib/tmpfiles.d
MODLOADDIR ?= /usr/lib/modules-load.d

.PHONY: install uninstall

install:
	install -d "$(DESTDIR)$(BINDIR)" "$(DESTDIR)$(DATADIR)" "$(DESTDIR)$(SYSTEMDDIR)" "$(DESTDIR)$(TMPFILESDIR)" "$(DESTDIR)$(MODLOADDIR)"
	if [ -f anki_mapper.py ]; then install -m 0644 anki_mapper.py "$(DESTDIR)$(DATADIR)/anki_mapper.py"; fi
	if [ -f anki-mapper ]; then install -m 0755 anki-mapper "$(DESTDIR)$(BINDIR)/anki-mapper"; fi
	if [ -f anki-mapper.service ]; then install -m 0644 anki-mapper.service "$(DESTDIR)$(SYSTEMDDIR)/anki-mapper.service"; fi
	if [ -f packaging/common/anki-uinput.conf ]; then \
		install -m 0644 packaging/common/anki-uinput.conf "$(DESTDIR)$(TMPFILESDIR)/anki-uinput.conf"; \
		install -m 0644 packaging/common/anki-uinput.conf "$(DESTDIR)$(MODLOADDIR)/anki-uinput.conf"; \
	fi

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/anki-mapper" "$(DESTDIR)$(DATADIR)/anki_mapper.py" \
	      "$(DESTDIR)$(SYSTEMDDIR)/anki-mapper.service" \
	      "$(DESTDIR)$(TMPFILESDIR)/anki-uinput.conf" "$(DESTDIR)$(MODLOADDIR)/anki-uinput.conf"
