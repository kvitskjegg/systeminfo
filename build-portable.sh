#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
cargo build --release
name="Systeminfo-2.0.0-beta.2-linux-$(uname -m)"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
install -Dm755 target/release/systeminfo-slint "$stage/$name/Systeminfo"
cp LICENSE README.md "$stage/$name/"
tar -czf "$name.tar.gz" -C "$stage" "$name"
