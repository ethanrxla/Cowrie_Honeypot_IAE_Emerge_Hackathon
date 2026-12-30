#!/bin/sh
set -eu
out=$(cd "$1" && pwd)
cd "$out"
case "$2" in
    ssh) exec ./target/release/cowrie-bridge "$out/sensor" "$out/site.toml" ;;
    telnet) exec ./sensor --config "$out/site.toml" --telnet ;;
    dashboard) exec ./monitor ;;
    *) echo "expected ssh, telnet or dashboard" >&2; exit 2 ;;
esac
