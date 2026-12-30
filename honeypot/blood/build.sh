#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
sh "$here/stage.sh" "$1" "$2"
out=$(cd "$2" && pwd)
grep -Fxq 'kernel_version = "6.12.34+rpt-rpi-2712"' "$out/site.toml" || { echo "Unexpected staged Pi kernel" >&2; exit 1; }
export CARGO_TARGET_DIR="$out/target"
(
    cd "$out/engine/blood"
    blood check
    blood lint
    blood test
    # Blood binds each database to one workspace, and this build stages its own.
    python3 "$here/honeyfs.py" "$out/honeyfs"
    (unset BLOOD_DB; python3 tools/build.py --entry cowrie.main --honeyfs "$out/honeyfs" -o "$out/sensor")
    cargo build --release --locked --manifest-path transport-rs/Cargo.toml
)
(
    cd "$here/dashboard"
    dashboard_db="$out/dashboard-db"
    if [ -n "${BLOOD_DB:-}" ]; then dashboard_db="${BLOOD_DB%/}-dashboard"; fi
    BLOOD_DB="$dashboard_db" blood build -o "$out/monitor"
)
