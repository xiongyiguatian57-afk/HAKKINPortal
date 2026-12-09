param(
  [string]$Path = ""
)
# Rewrites #appVersionCode in index.html to the current local time (yyyyMMddHHmm).
# The value is baked into the file content, so it does NOT depend on the
# file timestamp or the date when the page is viewed.
$ErrorActionPreference = "Stop"

if (-not $Path) { $Path = Join-Path $PSScriptRoot "index.html" }
if (-not (Test-Path -LiteralPath $Path)) { throw "index.html not found: $Path" }

$raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
$pattern = '(?s)(<span[^>]*id="appVersionCode"[^>]*>).*?(</span>)'
if ($raw -notmatch $pattern) { throw "appVersionCode element not found in: $Path" }

$ts = Get-Date -Format "yyyyMMddHHmm"
# Use a MatchEvaluator: group 1 = opening <span ...>, group 2 = closing </span>.
$out = [regex]::Replace($raw, $pattern, { param($m) $m.Groups[1].Value + $ts + $m.Groups[2].Value })
[System.IO.File]::WriteAllText($Path, $out, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "stamped: $ts -> $Path"
