param([Parameter(Mandatory)][string]$Out, [Parameter(Mandatory)][ValidateSet("ssh","telnet","dashboard")][string]$Mode)
$ErrorActionPreference = "Stop"
$dir = (Resolve-Path $Out).Path
Push-Location $dir
try {
    switch ($Mode) {
        "ssh" { & "$dir/target/release/cowrie-bridge.exe" "$dir/sensor.exe" "$dir/site.toml" }
        "telnet" { & "$dir/sensor.exe" --config "$dir/site.toml" --telnet }
        "dashboard" { & "$dir/monitor.exe" }
    }
    if ($LASTEXITCODE) { throw "Process exited with code $LASTEXITCODE" }
} finally { Pop-Location }
