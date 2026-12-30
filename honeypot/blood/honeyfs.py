"""Collect the bait files for a full sensor build: honeypot/bait.sh plus the honeyfs folder here."""
import calendar
import os
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
FILE = re.compile(r"cat << 'EOF' > \"\$COWRIE_DIR/honeyfs/([^\"]+)\"\n(.*?)^EOF$", re.S | re.M)
# Last change to the simulated Pi, after the newest line in its auth.log.
STAMP = calendar.timegm((2026, 4, 22, 3, 22, 17))


def main():
    out = Path(sys.argv[1])
    out.mkdir(parents=True)
    script = (HERE.parent / "bait.sh").read_text(encoding="utf-8")
    files = FILE.findall(script)
    if not files:
        raise SystemExit("no bait files found in bait.sh")
    for name, text in files:
        dest = out / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(text.encode())
    (out / "etc/hostname").write_bytes(b"pi-sensor-gateway\n")
    (out / "opt/sensor").mkdir(parents=True)
    shutil.copytree(HERE / "honeyfs", out, dirs_exist_ok=True)
    for path in [out, *out.rglob("*")]:
        if path.is_file():
            path.write_bytes(path.read_bytes().replace(b"\r\n", b"\n"))
    for path in [*out.rglob("*"), out]:
        os.utime(path, (STAMP, STAMP))


main()
