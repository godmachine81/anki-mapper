Name:           anki-mapper
Version:        0.1.0
Release:        1%{?dist}
Summary:        Bluetooth HID input remapper for Linux using evdev and uinput

License:        MIT
URL:            https://github.com/godmachine81/anki-mapper
Source0:        %{url}/archive/v%{version}/%{name}-%{version}.tar.gz

BuildArch:      noarch
BuildRequires:  systemd-rpm-macros
Requires:       python3
Requires:       python3-evdev
Requires:       bluez
Requires:       systemd
Requires(post): systemd
Requires(preun):systemd
Requires(postun):systemd

%description
anki-mapper matches paired Bluetooth HID remotes by hardware address
(device.uniq) and emits mapped key events through uinput for Anki and other
applications on Linux.

%prep
%autosetup

%build
# Pure Python / shell scripts; no compiled build step required

%install
%make_install PREFIX=%{_prefix} SYSTEMDDIR=%{_unitdir} TMPFILESDIR=%{_tmpfilesdir} MODLOADDIR=%{_modulesloaddir}

%post
%systemd_post anki-mapper.service
%tmpfiles_create %{_tmpfilesdir}/anki-uinput.conf

%preun
%systemd_preun anki-mapper.service

%postun
%systemd_postun_with_restart anki-mapper.service

%files
%license LICENSE
%doc README.md
%{_bindir}/anki-mapper
%{_datadir}/anki-mapper/
%{_unitdir}/anki-mapper.service
%{_tmpfilesdir}/anki-uinput.conf
%{_modulesloaddir}/anki-uinput.conf

%changelog
* Sat Dec 05 2026 Ricky Lance Poore <godmachine81@users.noreply.github.com> - 0.1.0-1
- Initial Fedora RPM packaging scaffold for anki-mapper
