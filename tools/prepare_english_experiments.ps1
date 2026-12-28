param([Parameter(Mandatory=$true)][string]$Source)
$ErrorActionPreference = 'Stop'
$repository = Split-Path $PSScriptRoot -Parent
$destination = Join-Path $repository 'experiments'
if (Test-Path -LiteralPath $destination) { throw 'Destination already exists. Refusing to overwrite an existing release.' }
Copy-Item -LiteralPath $Source -Destination $destination -Recurse
$utf8 = [System.Text.UTF8Encoding]::new($false)
function Write-ReleaseText([string]$Path, [string]$Text) {
    [System.IO.File]::WriteAllText($Path, $Text.Replace("`r`n","`n"), $utf8)
}
$index = @(Import-Csv -LiteralPath (Join-Path $Source 'EXPERIMENT_INDEX.csv'))
$results = @(Import-Csv -LiteralPath (Join-Path $Source 'RESULTS_TO_CODE_DATA.csv'))
$sections = @('Section 8.4','Section 8.5','Section 8.6','Section 8.7','Section 9.1','Section 9.2','Section 9.3','Appendix A.6','Appendix A.10','Appendix A.11','Appendix A.1; R2-5; AE5','Appendix A.2; R2-6; AE5','Appendix A.9; R2-6; AE3','Appendix A.12','R2-1; Detailed Comment 1','R2-6; Detailed Comment 6','AE7','Supplement F10','AE7')
$descriptions = @('Figure 6: full-track Gaussian and mixed-noise phase resolution','Figure 7 and Table 4: distance sweep','Figure 9 and Table 6: known-height simulations','Figure 10 and Table 8: free-3D simulations','Figure 12 and Table 9: ground-vehicle experiment','Figure 13 and Table 10: UAV experiment','Table 11: all 30 ablation RMSE values','Theorem 2: covariance, information, and CRLB checks','Figures 15 and 16: known-height trajectories','Figures 17 and 18: free-3D trajectories','Ideal AATWR timing simulation','Phase-offset calibration and holdout validation','Table 12: independent Twister seeds 6211 through 6214','Table 13: tail errors in the robot experiments','Response Figures R1 through R3: geometry checks','Response Figure R4: logged phase residuals and hardware audit','Pooled RMSE across five evaluation categories','Independent-calibration full-covariance sensitivity','Matched input/output filtering sensitivity in 27 conditions')
for ($i=0; $i -lt $index.Count; $i++) {
    $index[$i].Article_or_Response = $sections[$i]
    $index[$i].Result = $descriptions[$i]
    $results[$i].Section = $sections[$i]
    $results[$i].Result = $descriptions[$i]
    $folder = Join-Path $destination $index[$i].Folder
    $inputs = ($results[$i].InputFiles -split ' \| ' | Where-Object { $_ } | ForEach-Object { '- `' + $_ + '`' }) -join "`n"
    if (-not $inputs) { $inputs = 'The script generates its own synthetic observations.' }
    $outputs = ($results[$i].PrimaryOutputs -split '; ' | ForEach-Object { '- `' + $_ + '`' }) -join "`n"
    $readme = @"
# $($sections[$i])

$($descriptions[$i]).

## Run

Use MATLAB R2024b with Statistics and Machine Learning Toolbox. Set Current Folder to this experiment directory and run the following commands.

``````matlab
clear functions
run_experiment
``````

This numbered directory is self-contained. Its code, required inputs, and outputs are in ``code``, ``data``, and ``output``. No other numbered directory is required. Run only one experiment at a time to avoid MATLAB function-name collisions.

## Inputs

$inputs

## Primary outputs

$outputs

Additional generated files and the execution diary are written into ``output``. Existing output files are reference results and are overwritten when rerunning. Historical figure filenames are retained for compatibility. Use the mapping above to identify manuscript figures.

## Interpretation and checks

Position errors use centimeters. Main localization comparisons apply no additional estimator input or output filtering. Supplied robot MAT files contain processed benchmark observations. Their construction includes phase reconstructed from motion-capture geometry and resampled logged residuals. These results do not independently validate raw online phase acquisition. See the package-level DATA_FORMAT.md for provenance and units.

Pooled position RMSE is ``sqrt(sum(PosSSE)/sum(PosN))``. Computation times depend on hardware and load. Where present, ``data/expected_metrics.csv`` is used only after estimation. All ``AllStatisticsMatch`` entries in ``output/numeric_validation.csv`` should equal 1. In experiments 07 and 17, all 30 ``Matches_To_2dp`` entries in ``output/Table11_Rerun_Comparison.csv`` should equal 1.

``FILES.csv`` records SHA-256 hashes of source, documentation, and inputs. The package-level validation tables distinguish checks performed on the source package from checks performed on this English release. Existing ``output/USED_CODE.csv`` files can contain paths from the machine that generated those results.
"@
    Write-ReleaseText (Join-Path $folder 'README.md') $readme
}
$index | Export-Csv -LiteralPath (Join-Path $destination 'EXPERIMENT_INDEX.csv') -NoTypeInformation -Encoding utf8
$results | Export-Csv -LiteralPath (Join-Path $destination 'RESULTS_TO_CODE_DATA.csv') -NoTypeInformation -Encoding utf8
$responses = @(
    [pscustomobject]@{Response='R1-1 to R1-3';ExperimentFolders='02-07,17';Evidence='Joint baselines, main comparison results, and ablations'},
    [pscustomobject]@{Response='R1-4; R2-2; Detailed Comment 2';ExperimentFolders='08';Evidence='Full covariance and local CRLB verification'},
    [pscustomobject]@{Response='R1-5; R2-6';ExperimentFolders='03,04,16';Evidence='Coplanar array coordinates and hardware-data audit'},
    [pscustomobject]@{Response='R2-1; Detailed Comment 1';ExperimentFolders='15';Evidence='Noise-free geometry and finite-baseline checks'},
    [pscustomobject]@{Response='R2-3; Detailed Comment 3';ExperimentFolders='02-07,14,17';Evidence='Recomputed metrics, pooled RMSE, and tail errors'},
    [pscustomobject]@{Response='R2-4; Detailed Comment 4; AE1; AE6';ExperimentFolders='02-07,17';Evidence='Joint baselines, main comparison results, and ablations'},
    [pscustomobject]@{Response='R2-5; Detailed Comment 5; AE5';ExperimentFolders='01,11,12';Evidence='Range-initialized phase recovery, AATWR, and calibration'},
    [pscustomobject]@{Response='R2-6; Detailed Comment 6; AE3';ExperimentFolders='12-16';Evidence='Calibration, independent seeds, tail errors, and logged residuals'},
    [pscustomobject]@{Response='AE7';ExperimentFolders='17,19';Evidence='Unfiltered pooled RMSE (17) and filtering sensitivity across 27 conditions (19)'}
)
$responses | Export-Csv -LiteralPath (Join-Path $destination 'RESPONSE_TO_EXPERIMENT.csv') -NoTypeInformation -Encoding utf8
# Translate comments only. Numerical statements and archived inputs remain unchanged.
$translations = @{'PCTOA算法'='PCTOA algorithm';'mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形'='mode: 1 rectangular 2x2; 2 right-angle; 3 equilateral triangle; 4 irregular quadrilateral';'方位角（-180°~180°）'='Azimuth in degrees, [-180, 180]';'仰角（-90°~90°）'='Elevation in degrees, [-90, 90]';'距离测量'='Range measurements';'加高斯噪声'='Add Gaussian noise';'加重尾噪声'='Add heavy-tailed noise';'加角度关联噪声'='Add elevation-dependent bias';'加NLOS噪声'='Add synthetic outlier noise';'测试代码'='Diagnostic alternative';'相位测量'='Phase measurements';'距离差'='Range difference';'加大噪声'='Add large-noise component'}
foreach ($m in Get-ChildItem -LiteralPath $destination -Recurse -Filter '*.m') {
    $before = [System.IO.File]::ReadAllText($m.FullName)
    $after = $before
    foreach ($key in $translations.Keys) { $after = $after.Replace($key,$translations[$key]) }
    if ($after -cne $before) { Write-ReleaseText $m.FullName $after }
}
$obsolete = Join-Path $destination 'README_运行说明.md'
if (Test-Path -LiteralPath $obsolete) { Remove-Item -LiteralPath $obsolete }
Move-Item -LiteralPath (Join-Path $destination 'VALIDATION.csv') -Destination (Join-Path $destination 'SOURCE_VALIDATION.csv')
Write-Output "Prepared $($index.Count) independent experiments in $destination"
