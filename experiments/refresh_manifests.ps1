$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$directories = Get-ChildItem -LiteralPath $root -Directory | Where-Object { $_.Name -match '^\d\d_' }
foreach ($directory in $directories) {
    $rows = Get-ChildItem -LiteralPath $directory.FullName -File -Recurse |
        Where-Object { $_.FullName.Substring($directory.FullName.Length + 1) -notmatch '^output[\\/]' -and $_.Name -ne 'FILES.csv' } |
        Sort-Object FullName | ForEach-Object {
            [pscustomobject]@{ Path = $_.FullName.Substring($directory.FullName.Length + 1).Replace('\','/'); Bytes = $_.Length; SHA256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant() }
        }
    $rows | Export-Csv -LiteralPath (Join-Path $directory.FullName 'FILES.csv') -NoTypeInformation -Encoding utf8
}
$rows = Get-ChildItem -LiteralPath $root -File -Recurse |
    Where-Object { $_.Name -ne 'RELEASE_FILES.csv' -and $_.Extension -ne '.log' -and $_.Name -ne 'USED_CODE.csv' } |
    Sort-Object FullName | ForEach-Object {
        [pscustomobject]@{ Path = $_.FullName.Substring($root.Length + 1).Replace('\','/'); Bytes = $_.Length; SHA256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant() }
    }
$rows | Export-Csv -LiteralPath (Join-Path $root 'RELEASE_FILES.csv') -NoTypeInformation -Encoding utf8
foreach ($row in $rows) {
    $file = Join-Path $root $row.Path
    if ((Get-Item -LiteralPath $file).Length -ne $row.Bytes -or (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant() -ne $row.SHA256) { throw "Manifest mismatch: $file" }
}
Write-Host "Verified $($rows.Count) release file hashes."
