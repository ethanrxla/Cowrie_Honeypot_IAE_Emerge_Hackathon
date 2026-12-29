#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
engine=$1
out=$2
mkdir -p "$out"
mkdir "$out/engine"
git -C "$engine" archive -o "$(cd "$out" && pwd)/engine.tar" "$(cat "$here/engine.rev")" blood
tar -xf "$out/engine.tar" -C "$out/engine"
cp "$here"/*.blood "$out/engine/blood/src/"
cp "$out/engine/blood/cowrie.toml" "$out/site.toml"
sed -i 's/svr04/pi-sensor-gateway/;s/6.1.0-21-amd64/6.12.34+rpt-rpi-2712/;s/model = ""/model = "qwen2.5:1.5b"/;s/backend = "disabled"/backend = "ollama"/;s/arch = "linux-x64-lsb"/arch = "aarch64"/' "$out/site.toml"
