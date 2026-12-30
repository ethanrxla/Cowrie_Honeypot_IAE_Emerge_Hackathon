param([Parameter(Mandatory)][string]$Engine, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = "Stop"
& "$PSScriptRoot/stage.ps1" -Engine $Engine -Out $Out
$dir = (Resolve-Path $Out).Path
if ((Get-Content "$dir/site.toml") -notcontains 'kernel_version = "6.12.34+rpt-rpi-2712"') {
    throw "Unexpected staged Pi kernel"
}
$engineDb = $env:BLOOD_DB
Push-Location "$dir/engine/blood"
try {
    foreach ($step in "check","lint","test") {
        & blood $step
        if ($LASTEXITCODE) { throw "Blood $step failed" }
    }
    # Blood binds each database to one workspace, and this build stages its own.
    $env:BLOOD_DB = $null
    python "$PSScriptRoot/honeyfs.py" "$dir/honeyfs"
    if ($LASTEXITCODE) { throw "Bait files failed" }
    python tools/build.py --entry cowrie.main --honeyfs "$dir/honeyfs" -o "$dir/sensor.exe"
    if ($LASTEXITCODE) { throw "Sensor build failed" }
    cargo build --release --locked --manifest-path transport-rs/Cargo.toml --target-dir "$dir/target"
    if ($LASTEXITCODE) { throw "Bridge build failed" }
    Set-Location "$PSScriptRoot/dashboard"
    # Blood binds each database to one workspace.
    $env:BLOOD_DB = "$dir/dashboard-db"
    blood build -o "$dir/monitor.exe"
    if ($LASTEXITCODE) { throw "Dashboard build failed" }
} finally {
    $env:BLOOD_DB = $engineDb
    Pop-Location
}
