<p align="center"><img src="Systeminfo.svg" width="88" alt=""></p>
<h1 align="center">Systeminfo</h1>
<p align="center">System information at a glance · Linux Desktop Tools · 2.0.0-beta.2</p>

Systeminfo shows your Linux distribution, desktop, hardware and resource usage in one window. Copy a report for troubleshooting or save it as a text file. The interface is built with Rust and Slint.

## Download

[![openSUSE RPM](https://img.shields.io/badge/openSUSE-RPM-73ba25?style=for-the-badge)](https://software.opensuse.org/download.html?project=home%3Abjarte_k&package=Systeminfo)
[![Fedora 45 RPM](https://img.shields.io/badge/Fedora_45-RPM-294172?style=for-the-badge)](https://download.opensuse.org/repositories/home:/bjarte_k/Fedora_45/)
[![Flatpak x86_64](https://img.shields.io/badge/Flatpak-x86__64-4a90d9?style=for-the-badge)](https://github.com/kvitskjegg/systeminfo/releases/download/v2.0.0-beta.2/Systeminfo-2.0.0-beta.2-x86_64.flatpak)
[![Portable Linux x86_64](https://img.shields.io/badge/Portable_Linux-tar.gz-555555?style=for-the-badge)](https://github.com/kvitskjegg/systeminfo/releases/download/v2.0.0-beta.2/Systeminfo-2.0.0-beta.2-linux-x86_64.tar.gz)

[Release notes](https://github.com/kvitskjegg/systeminfo/releases/tag/v2.0.0-beta.2) · [SHA256SUMS](https://github.com/kvitskjegg/systeminfo/releases/download/v2.0.0-beta.2/SHA256SUMS)

The RPM links open the project's openSUSE Build Service packages. The Flatpak and portable buttons download the beta directly. To verify a download, save SHA256SUMS in the same folder and run `sha256sum -c --ignore-missing SHA256SUMS`. Check that your chosen file is listed as OK.

![Systeminfo dashboard](Skjermbilete_20261212_174031.png)

## Install and run

### openSUSE and Fedora

On openSUSE, follow the RPM link and select your distribution. If the project repository is already enabled, run `sudo zypper install Systeminfo`.

On Fedora 45, open the RPM link, select your architecture and download the Systeminfo RPM. Run `sudo dnf install ./Systeminfo-*.rpm` from a folder containing only the selected RPM. Launch Systeminfo from the applications menu.

### Flatpak

**Permissions** — Systeminfo uses `flatpak-spawn --host` to run system queries, including Bash scripts, as your user outside the sandbox. This permission allows arbitrary commands with your user privileges. It also reads host OS files for distribution icons. Install only a build you trust.

With Flatpak installed, open a terminal in the download folder and run

```sh
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub org.freedesktop.Platform//25.08
flatpak install --user ./Systeminfo-2.0.0-beta.2-x86_64.flatpak
flatpak run no.bjarte.Systeminfo
```

Flathub supplies the runtime. Systeminfo comes from the downloaded bundle. To replace a previous local build, close Systeminfo and add `--reinstall` to the bundle installation command.

### Portable Linux

Extract the archive and start the executable as your regular user.

```sh
tar -xzf Systeminfo-2.0.0-beta.2-linux-x86_64.tar.gz
cd Systeminfo-2.0.0-beta.2-linux-x86_64
./Systeminfo
```

The portable build uses system libraries and utilities. It was built on openSUSE Tumbleweed. Older distributions may require a local build.

## Using Systeminfo

- Choose Green, Purple, Light or Black. Systeminfo remembers your choice.
- Use Refresh for a full scan or enable Auto refresh for live readings.
- Enable NVIDIA monitoring to see GPU temperature, memory use and other readings when `nvidia-smi` is available. Monitoring starts disabled. A graphics scan can still wake a discrete GPU.
- Installed packages counts the distribution's native packages using RPM, dpkg or pacman. Missing sensors and batteries can appear as N/A in virtual machines.
- Save report writes to your home directory or, in Flatpak, `~/.var/app/no.bjarte.Systeminfo/data/`. Review the username, hostname and local IP before sharing a report.

## Build from source

Use Rust 1.96 or newer for the locked dependencies, Cargo, a C/C++ toolchain, pkg-config and development files for Fontconfig and xkbcommon. Systeminfo uses Bash and host utilities such as ip, free, lspci and sensors. Graphics details depend on glxinfo, vulkaninfo and the installed drivers.

```sh
git clone https://github.com/kvitskjegg/systeminfo.git
cd systeminfo
cargo run --release --locked
```

| Command | Result |
| --- | --- |
| `./build-portable.sh` | Creates a Linux tarball for the current architecture. |
| `./build-flatpak.sh` | Adds the user Flathub remote if missing, installs SDK components, builds with network access, installs and launches the app, and exports the bundle. Requires Flatpak and flatpak-builder. |
| `./prepare-deb.sh` | Builds a test DEB on Debian or Ubuntu using dpkg-deb. Check dependencies on the target release. |
| `./prepare-obs.sh` | Vendors dependencies, checks an offline build and writes RPM sources and metadata to `../Systeminfo-obs-beta.2/`. Run in a clean checkout because it replaces the local Cargo source configuration. |

## Compatibility

The 2.0.0 beta series has been tested on openSUSE Tumbleweed, Ubuntu 26.04.1 LTS, CachyOS and Fedora 45. The Fedora 44 OBS build used Rust 1.94.1, which is too old for this dependency set.

[Linux Desktop Tools](https://linuxdesktoptools.rf.gd) · [Report an issue](https://github.com/kvitskjegg/systeminfo/issues) · [GPL-3.0-or-later](LICENSE)
