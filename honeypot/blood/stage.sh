#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
engine=$1
out=$2
mkdir -p "$out"
mkdir "$out/engine"
git -C "$engine" archive -o "$(cd "$out" && pwd)/engine.tar" "$(tr -d '\r' < "$here/engine.rev")" blood src/cowrie
tar -xf "$out/engine.tar" -C "$out/engine"
cp "$here"/*.blood "$out/engine/blood/src/"
cp "$out/engine/blood/cowrie.toml" "$out/site.toml"
sed -i 's/svr04/pi-sensor-gateway/;s|#1 SMP PREEMPT_DYNAMIC Debian 6.12.48-1 (2025-09-20)|#1 SMP PREEMPT Debian 1:6.12.34-1+rpt1 (2025-06-15)|;s/6[.]12[.]48+deb13-amd64/6.12.34+rpt-rpi-2712/;s/model = ""/model = "qwen2.5-coder:3b"/;s/backend = "disabled"/backend = "ollama"/;s/arch = "linux-x64-lsb"/arch = "aarch64"/' "$out/site.toml"
