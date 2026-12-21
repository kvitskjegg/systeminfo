#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
id=no.bjarte.Systeminfo
echo 'Local test: org.freedesktop.Flatpak allows commands on the host as your user.'
echo 'Cargo downloads dependencies during the build.'
for tool in flatpak flatpak-builder; do
    command -v "$tool" >/dev/null || { echo "Missing $tool"; exit 1; }
done
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.freedesktop.{Platform,Sdk,Sdk.Extension.rust-stable}//25.08
root=$PWD
mkdir -p .flatpak-build
cd .flatpak-build
stage=$(mktemp -d "$PWD/stage.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mkdir "$stage/app"
cp "$root/$id.yml" "$stage/"
cp -r "$root"/{Cargo.toml,build.rs,src,ui,Systeminfo.svg,LICENSE} "$stage/app/"
if [[ -f "$root/Cargo.lock" ]]; then cp "$root/Cargo.lock" "$stage/app/"; fi
sed -e "s|^Exec=.*|Exec=Systeminfo|" -e "s|^Icon=.*|Icon=$id|" -e 's/^Name=Systeminfo$/Name=Systeminfo (Flatpak)/' "$root/Systeminfo.desktop" > "$stage/app/Systeminfo.desktop"
sed "s|>Systeminfo.desktop<|>$id.desktop<|" "$root/Systeminfo.metainfo.xml" > "$stage/app/Systeminfo.metainfo.xml"
flatpak-builder --user --force-clean --repo=repo --install build-dir "$stage/$id.yml"
bundle="$root/Systeminfo-2.0.0-beta.2-$(flatpak --default-arch).flatpak"
flatpak build-bundle repo "$bundle" "$id" master
echo "Bundle: $bundle"
flatpak run "$id"
