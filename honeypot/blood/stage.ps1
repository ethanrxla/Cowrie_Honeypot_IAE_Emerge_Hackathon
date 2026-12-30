param([Parameter(Mandatory)][string]$Engine, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = "Stop"
$dest = New-Item -ItemType Directory -Path "$Out/engine"
git -C $Engine archive -o "$($dest.FullName)/engine.tar" (Get-Content "$PSScriptRoot/engine.rev") blood src/cowrie
if ($LASTEXITCODE) { throw "Engine revision unavailable" }
# Git Bash puts its own tar first, and that one cannot read C:/ paths.
& "$env:SystemRoot/System32/tar.exe" -xf "$dest/engine.tar" -C $dest.FullName
if ($LASTEXITCODE) { throw "Engine archive extraction failed" }
Copy-Item "$PSScriptRoot/*.blood" "$dest/blood/src/"
$config = (Get-Content "$dest/blood/cowrie.toml" -Raw).Replace('svr04','pi-sensor-gateway').Replace('#1 SMP PREEMPT_DYNAMIC Debian 6.12.48-1 (2025-09-20)','#1 SMP PREEMPT Debian 1:6.12.34-1+rpt1 (2025-06-15)').Replace('6.12.48+deb13-amd64','6.12.34+rpt-rpi-2712').Replace('model = ""','model = "qwen2.5-coder:3b"').Replace('backend = "disabled"','backend = "ollama"').Replace('arch = "linux-x64-lsb"','arch = "aarch64"')
[IO.File]::WriteAllText("$($dest.Parent.FullName)/site.toml", $config)
