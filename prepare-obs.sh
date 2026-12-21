#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p .cargo
if [[ ! -f Cargo.lock ]]; then cargo generate-lockfile; fi
rm -f .cargo/config.toml
cargo vendor --locked vendor > .cargo/config.toml.tmp
mv .cargo/config.toml.tmp .cargo/config.toml
cargo build --release --offline --locked
out="$(pwd)/../Systeminfo-obs-beta.2"
mkdir -p "$out"
# Include the lockfile and vendor configuration in the source archive.
name=Systeminfo-2.0.0-beta.2
tar -czf "$out/$name.tar.gz" --transform="s,^,$name/," Cargo.toml Cargo.lock build.rs README.md LICENSE src ui .cargo/config.toml Systeminfo.desktop Systeminfo.metainfo.xml Systeminfo.svg
tar -czf "$out/vendor.tar.gz" vendor
cp Systeminfo.spec Systeminfo.changes "$out/"
printf 'OBS files: %s\n' "$out"
