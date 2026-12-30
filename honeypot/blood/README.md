# Blood site build

Use Blood 0.0.26, a Rust toolchain and a checkout of ethanrxla/blood_cowrie containing the revision in engine.rev (on branch main). Stage into a fresh output directory. Both scripts read the committed engine and keep the checkout unchanged.

The builds check the generated Pi kernel before compiling because the engine applies site.toml after profile initialization.

    sh stage.sh /path/to/blood_cowrie /path/to/output
    ./stage.ps1 -Engine D:/path/to/blood_cowrie -Out D:/path/to/output

From output/engine/blood run blood test, then build the sensor with the full filesystem and the bait files:

    python honeyfs.py /path/to/output/honeyfs
    python tools/build.py --entry cowrie.main --honeyfs /path/to/output/honeyfs -o /path/to/output/sensor

honeyfs.py takes the files from ../bait.sh and adds the honeyfs folder here. All keys and passwords in them are fake. Run the first command from this directory and the second from output/engine/blood. Build the temporary bridge with cargo build --locked --release --manifest-path transport-rs/Cargo.toml. Pass the sensor executable and output/site.toml as the two arguments to cowrie-bridge. Listeners are disabled initially. Configure a test user database and host key before enabling SSH. Use an isolated loopback profile with port 0 for tests.

The site profile replaces the default profile module only in staging. It uses the static table, session shell, loopback Ollama, an opt-in Bedrock path and a fallback. Cache keys with sensitive content have synthetic responses. Identity and shell variables follow the active session. The original Python sources remain for comparison.

Ollama answers only for programs this Pi would have, such as systemctl or ss. Anything else is reported as not found. The prompt in profile.blood carries facts and sample output, because the model invents hosts and disks without them. Pull the model first with ollama pull qwen2.5-coder:3b. If Ollama is down, the visitor sees an ordinary out-of-memory error.

Cloud requests require SVCD_ENABLE_CLOUD=1, AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY. AWS_SESSION_TOKEN is optional. The supported AWS_REGION values are us-east-1 (default), us-east-2 and us-west-2. Only enable cloud if sending selected command text, simulated user, host and directory to Bedrock is acceptable. Live service behavior has not been verified.

SVCD_METRICS selects a private JSONL file (default metrics.jsonl). Each row has ts, session, cmd, tier, latency_ms plus level, timestamp and status. The legacy dashboard groups local runtime and edge inference together. Do not commit metrics or expose this file publicly.

## Build and run

For an end-to-end native build, use build.sh or build.ps1 instead of stage.sh or stage.ps1, with the same two parameters. The output directory must be new. Install the Blood compiler and Rust toolchain separately. Each run command starts one foreground process. No scheduled tasks or services are installed.

The dashboard uses a separate Blood database. For WSL builds with output on a Windows drive, set BLOOD_DB to a new path in a private Linux directory, for example `export BLOOD_DB="$(mktemp -d)/db"`. The shell script uses a sibling database with the suffix `-dashboard`. Blood may reject a database on a Windows mount that reports group or world write access.

    sh run.sh /path/to/output dashboard
    ./run.ps1 -Out D:/path/to/output -Mode dashboard

The other modes are ssh and telnet. The dashboard prints a loopback URL with a dynamically assigned port. Set SVCD_PORT for a fixed one. It reloads metrics on each request. Totals cover the current file, which starts over when it reaches 32 MiB. Rotate the input file for long runs. Aggregate stats and the fifteen most recent commands are available at /api/stats and /api/recent. Rendered commands are inserted as text.

The Pi profile simulates the cost of full root searches and installed-package listings with a 320-459 ms delay. Host network probes receive local errors. The red-team harness uses an optional clean Pi. Without one, the fixture yields None and tests without a cached comparison skip.

Run the black-box suite from this directory with Python 3.11+, pytest and Paramiko installed. The wrapper uses only a temporary loopback listener, a generated key, a synthetic account and a temporary metrics file. It disables cloud, Ollama and downloads, and checks isolation across exec channels before running pytest.

    python check_loopback.py /path/to/output/target/release/cowrie-bridge /path/to/output/sensor /path/to/output/site.toml
    python dashboard/check_monitor.py /path/to/output/monitor
