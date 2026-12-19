param([string]$ReleaseRoot = (Join-Path (Split-Path $PSScriptRoot -Parent) 'experiments'))
$ErrorActionPreference = 'Stop'
$ReleaseRoot = (Resolve-Path -LiteralPath $ReleaseRoot).Path
$manifest = @(Import-Csv -LiteralPath (Join-Path $ReleaseRoot 'RELEASE_FILES.csv'))
foreach ($entry in $manifest) {
    $file = Join-Path $ReleaseRoot $entry.Path
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing file: $($entry.Path)" }
    if ((Get-Item -LiteralPath $file).Length -ne [long]$entry.Bytes) { throw "Size mismatch: $($entry.Path)" }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant() -ne $entry.SHA256) { throw "Hash mismatch: $($entry.Path)" }
}
$validation = @(Import-Csv -LiteralPath (Join-Path $ReleaseRoot 'RELEASE_VALIDATION.csv'))
if ($validation.Count -ne 17 -or @($validation | Where-Object Passed -NE '1').Count -gt 0) { throw 'Expected 17 passing independent experiments.' }
$folders = @(Import-Csv -LiteralPath (Join-Path $ReleaseRoot 'EXPERIMENT_INDEX.csv'))
foreach ($folder in $folders) {
    if (-not (Test-Path -LiteralPath (Join-Path $ReleaseRoot "$($folder.Folder)/run_experiment.m"))) { throw "Missing runner: $($folder.Folder)" }
}
Write-Output "Verified $($manifest.Count) release files and all 17 passing experiment records."
