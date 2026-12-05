# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11,12,13} )
inherit python-single-r1 systemd tmpfiles

DESCRIPTION="Bluetooth HID input remapper for Linux using evdev and uinput"
HOMEPAGE="https://github.com/godmachine81/anki-mapper"
SRC_URI="https://github.com/godmachine81/${PN}/archive/v${PV}.tar.gz ->${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="${PYTHON_DEPS}
	$(python_gen_cond_dep 'dev-python/evdev[${PYTHON_USEDEP}]')
	net-wireless/bluez
	sys-apps/systemd
"
DEPEND="${RDEPEND}"

src_install() {
	emake install DESTDIR="${D}" PREFIX="/usr" \
		SYSTEMDDIR="$(systemd_get_systemunitdir)" \
		TMPFILESDIR="/usr/lib/tmpfiles.d" \
		MODLOADDIR="/usr/lib/modules-load.d"
	einstalldocs
}

pkg_postinst() {
	tmpfiles_process anki-uinput.conf
	systemd_reenable anki-mapper.service
}
