"""Exercise the Blood dashboard over the loopback socket it selects."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from urllib.request import build_opener, ProxyHandler

with tempfile.TemporaryDirectory() as folder:
    path = Path(folder) / "metrics.jsonl"
    row = dict(ts=1, timestamp="fixture", cmd="<untrusted>", tier="tier1_local",
               level="LOCAL_CACHE", status=0, latency_ms=2, session="example")
    path.write_text((json.dumps(row) + "\n") * 18 + "{")
    with subprocess.Popen([sys.argv[1]], stdout=subprocess.PIPE, text=True,
                          env=dict(os.environ, SVCD_METRICS=str(path))) as process:
        try:
            url = process.stdout.readline().strip()
            assert url.startswith("http://127.0.0.1:")
            http = build_opener(ProxyHandler({}))
            with http.open(url, timeout=4) as response:
                page = response.read()
                assert b"Command monitor" in page and b"<th>Session</th>" in page
            stats = json.load(http.open(url + "api/stats", timeout=4))
            assert stats["total"] == 18 and stats["session_count"] == 1, stats
            assert stats["avg_latency_ms"]["tier1_local"] == 2
            recent = json.load(http.open(url + "api/recent", timeout=4))
            assert len(recent) == 15 and recent[-1]["cmd"] == row["cmd"]
            print("Dashboard loopback passed")
        finally:
            process.kill()
