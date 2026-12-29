# Blood site build

Use Blood 0.0.26, a Rust toolchain and a checkout of ethanrxla/blood_cowrie containing the revision in engine.rev (branch blood/integrate). Stage into a fresh output directory. Both scripts read the committed engine and keep the checkout unchanged.

    sh stage.sh /path/to/blood_cowrie /path/to/output
    ./stage.ps1 -Engine D:/path/to/blood_cowrie -Out D:/path/to/output

From output/engine/blood run blood test and blood build -o /path/to/output/sensor (sensor.exe on Windows). Build the temporary bridge with cargo build --locked --release --manifest-path transport-rs/Cargo.toml. Pass the sensor executable and output/site.toml as the two arguments to cowrie-bridge. Listeners are disabled initially. Configure a test user database and host key before enabling SSH. Use an isolated loopback profile with port 0 for tests.

The site profile replaces the default profile module only in staging. It uses the static table, session shell, loopback Ollama, an opt-in Bedrock path and a fallback. Cache keys with sensitive content have synthetic responses. Identity and shell variables follow the active session. The original Python sources remain for comparison.

Cloud requests require SVCD_ENABLE_CLOUD=1, AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY. AWS_SESSION_TOKEN is optional. The supported AWS_REGION values are us-east-1 (default), us-east-2 and us-west-2. Only enable cloud if sending selected command text, simulated user, host and directory to Bedrock is acceptable. Live service behavior has not been verified.

SVCD_METRICS selects a private JSONL file (default metrics.jsonl). Each row has ts, session, cmd, tier, latency_ms plus level, timestamp and status. The legacy dashboard groups local runtime and edge inference together. Do not commit metrics or expose this file publicly.
