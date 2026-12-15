
<p align="center">
  <img src="Systeminfo.svg" width="96" alt="Systeminfo">
</p>

<h1 align="center">Systeminfo</h1>

<p align="center">
  System information at a glance.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-2.0.0_Beta_1-blue">
  <img src="https://img.shields.io/badge/openSUSE-supported-73ba25">
  <img src="https://img.shields.io/badge/Rust-Slint-orange">
  <img src="https://img.shields.io/badge/license-GPL--3.0-blue">
</p>

Systeminfo is a lightweight graphical system and hardware
information utility for Linux, written in Rust using Slint.

## Download & Installation

### openSUSE (recommended)

[![Download for openSUSE](https://img.shields.io/badge/Download_for-openSUSE-73ba25?style=for-the-badge&logo=opensuse&logoColor=white)](https://software.opensuse.org/download.html?project=home%3Abjarte_k&package=Systeminfo)

Select your distribution and follow the installation instructions.

If you already have the repository enabled:

```bash
sudo zypper in Systeminfo
```

Launch Systeminfo from your application menu.

### Portable Linux version (x86_64)

[![Download Linux](https://img.shields.io/badge/Download-Linux_x86__64-555555?style=for-the-badge&logo=linux&logoColor=white)](https://raw.githubusercontent.com/kvitskjegg/systeminfo/main/Systeminfo-2.0.0-beta.1-linux-x86_64.tar.gz)

No RPM installation required.

1. Download the tar.gz archive.
2. Extract the archive.
3. Open a terminal in the extracted folder.
4. Run:

```bash
chmod +x Systeminfo
./Systeminfo
```

Built on openSUSE Tumbleweed.
Cross-distribution compatibility

Systeminfo is designed to run on multiple Linux distributions, independently of the desktop environment.

Successfully tested on:
- openSUSE Tumbleweed – KDE Plasma / Wayland
- Ubuntu 26.04.1 LTS – GNOME / Wayland (QEMU/KVM)
A generic Linux x86_64 tar.gz package is available. Simply extract the archive and run ./Systeminfo. No installation required.

## Screenshot

![Systeminfo dashboard](Skjermbilete_20261212_174031.png)

## Features

- Modern, minimalist dashboard
- Four customizable color themes
- CPU temperature monitoring
- Memory, storage and battery indicators
- Optional NVIDIA GPU monitoring
- OpenGL and Vulkan information
- Automatic refresh
- Persistent settings
- System information export

## Technology

- Rust
- Slint GUI toolkit
- Wayland and X11

## Project links

- [Homepage](https://linuxdesktoptools.rf.gd/systeminfo/)
- [openSUSE Build Service](https://build.opensuse.org/package/show/home:bjarte_k/Systeminfo)
- [Report an issue](https://github.com/kvitskjegg/systeminfo/issues)

## Author

Bjarte Kaldestad

## License

[GPL-3.0-or-later](LICENSE)

---

*Simple interface. Powerful functionality.*
