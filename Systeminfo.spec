%define source_version 2.0.0-beta.2
Name:           Systeminfo
Version:        2.0.0~beta.2
Release:        0
Summary:        Graphical system and hardware information tool
License:        GPL-3.0-or-later
URL:            https://build.opensuse.org/package/show/home:bjarte_k/Systeminfo
Source0:        %{name}-%{source_version}.tar.gz
Source1:        vendor.tar.gz
BuildRequires:  cargo
BuildRequires:  rust
BuildRequires:  gcc-c++
BuildRequires:  pkgconfig(fontconfig)
BuildRequires:  pkgconfig(xkbcommon)
BuildRequires:  desktop-file-utils
BuildRequires:  hicolor-icon-theme
Requires:       bash
Requires:       coreutils
Requires:       gawk
Requires:       grep
Requires:       util-linux
Requires:       pciutils
Requires:       rpm
Recommends:     upower
%if 0%{?fedora}
BuildRequires:  pkgconf-pkg-config
BuildRequires:  libappstream-glib
Requires:       procps-ng
Requires:       iproute
Requires:       lm_sensors
Recommends:     glx-utils
Requires:       hostname
%else
BuildRequires:  pkg-config
BuildRequires:  appstream-glib
Requires:       procps
Requires:       iproute2
Requires:       sensors
Recommends:     Mesa-demo-x
%endif
Recommends:     vulkan-tools

%description
Systeminfo is a lightweight graphical tool for viewing Linux system and
hardware information, including CPU temperature, memory, storage, battery,
graphics devices, and optional NVIDIA telemetry. It supports color themes,
automatic refresh and system report export. Built with Rust and Slint.

%prep
%autosetup -n %{name}-%{source_version}
tar -xzf %{SOURCE1}

%build
cargo build --release --offline --locked

%install
install -Dpm0755 target/release/systeminfo-slint %{buildroot}%{_bindir}/Systeminfo
install -Dpm0644 Systeminfo.desktop %{buildroot}%{_datadir}/applications/Systeminfo.desktop
install -Dpm0644 Systeminfo.metainfo.xml %{buildroot}%{_datadir}/metainfo/Systeminfo.metainfo.xml
install -Dpm0644 Systeminfo.svg %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/Systeminfo.svg
desktop-file-validate %{buildroot}%{_datadir}/applications/Systeminfo.desktop
appstream-util validate-relax --nonet %{buildroot}%{_datadir}/metainfo/Systeminfo.metainfo.xml

%files
%license LICENSE
%doc README.md
%{_bindir}/Systeminfo
%{_datadir}/applications/Systeminfo.desktop
%{_datadir}/metainfo/Systeminfo.metainfo.xml
%{_datadir}/icons/hicolor/scalable/apps/Systeminfo.svg

%changelog
