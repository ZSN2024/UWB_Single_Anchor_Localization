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
$folders = @(Import-Csv -LiteralPath (Join-Path $ReleaseRoot 'EXPERIMENT_INDEX.csv'))
$validation = @(Import-Csv -LiteralPath (Join-Path $ReleaseRoot 'RELEASE_VALIDATION.csv'))
if ($validation.Count -ne $folders.Count) { throw 'Validation count differs from the experiment index.' }
if ($folders.Count -eq 0 -or ($folders.Number | Sort-Object -Unique).Count -ne $folders.Count) { throw 'Empty or duplicate experiment IDs.' }
foreach ($folder in $folders) {
    $record = @($validation | Where-Object { $_.Number -eq $folder.Number -and $_.Folder -eq $folder.Folder })
    if ($record.Count -ne 1 -or $record[0].Passed -ne '1') { throw "Missing, duplicate or failed validation: $($folder.Folder)" }
    if (-not (Test-Path -LiteralPath (Join-Path $ReleaseRoot "$($folder.Folder)/run_experiment.m"))) { throw "Missing runner: $($folder.Folder)" }
}
Write-Output "Verified $($manifest.Count) release files and all $($folders.Count) passing experiment records."
