param([string]$ReleaseRoot = (Join-Path (Split-Path $PSScriptRoot -Parent) 'experiments'))
$ErrorActionPreference = 'Stop'
$ReleaseRoot = (Resolve-Path -LiteralPath $ReleaseRoot).Path
function Get-ReleaseEntries([string]$Root, [bool]$ExcludeOutputs) {
    foreach ($file in Get-ChildItem -LiteralPath $Root -Recurse -File | Sort-Object FullName) {
        $relative = $file.FullName.Substring($Root.Length+1).Replace('\','/')
        if ($file.Name -eq 'RELEASE_FILES.csv') { continue }
        if ($ExcludeOutputs -and $file.Name -eq 'FILES.csv') { continue }
        if ($file.Extension -eq '.log' -or $file.Name -eq 'USED_CODE.csv') { continue }
        if ($ExcludeOutputs -and $relative.StartsWith('output/')) { continue }
        [pscustomobject]@{Path=$relative;Bytes=$file.Length;SHA256=(Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()}
    }
}
foreach ($folder in Get-ChildItem -LiteralPath $ReleaseRoot -Directory | Where-Object Name -Match '^\d{2}_') {
    Get-ReleaseEntries $folder.FullName $true | Export-Csv -LiteralPath (Join-Path $folder.FullName 'FILES.csv') -Encoding utf8
}
Get-ReleaseEntries $ReleaseRoot $false | Export-Csv -LiteralPath (Join-Path $ReleaseRoot 'RELEASE_FILES.csv') -Encoding utf8
