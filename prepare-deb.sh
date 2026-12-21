#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
arch=$(dpkg --print-architecture)
cargo build --release
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
install -Dm755 target/release/systeminfo-slint "$stage/usr/bin/Systeminfo"
install -Dm644 Systeminfo.desktop "$stage/usr/share/applications/Systeminfo.desktop"
install -Dm644 Systeminfo.svg "$stage/usr/share/icons/hicolor/scalable/apps/Systeminfo.svg"
install -Dm644 Systeminfo.metainfo.xml "$stage/usr/share/metainfo/Systeminfo.metainfo.xml"
install -Dm644 LICENSE "$stage/usr/share/doc/systeminfo/copyright"
mkdir "$stage/DEBIAN"
cat > "$stage/DEBIAN/control" <<CONTROL
Package: systeminfo
Version: 2.0.0~beta.2
Architecture: $arch
Maintainer: Bjarte Kaldestad <bjarte.kaldestad@gmail.com>
Depends: bash, coreutils, gawk, grep, procps, util-linux, pciutils, iproute2, libc6, libgcc-s1, libstdc++6, libfontconfig1, libxkbcommon0, libwayland-client0, libx11-6, libegl1
Recommends: lm-sensors, upower, mesa-utils, vulkan-tools
Description: View Linux system and hardware information
CONTROL
dpkg-deb --root-owner-group --build "$stage" "systeminfo_2.0.0~beta.2_${arch}.deb"
