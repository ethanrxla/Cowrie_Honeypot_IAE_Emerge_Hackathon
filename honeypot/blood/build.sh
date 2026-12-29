#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
sh "$here/stage.sh" "$1" "$2"
out=$(cd "$2" && pwd)
export CARGO_TARGET_DIR="$out/target"
(
    cd "$out/engine/blood"
    blood check
    blood lint
    blood test
    blood build -o "$out/sensor"
    cargo build --release --locked --manifest-path transport-rs/Cargo.toml
)
(
    cd "$here/dashboard"
    blood build -o "$out/monitor"
)
