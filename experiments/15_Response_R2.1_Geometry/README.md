# R2-1; Detailed Comment 1

Response Figures R1 through R3: geometry checks.

## Run

Use MATLAB R2024b with Statistics and Machine Learning Toolbox. Set Current Folder to this experiment directory and run the following commands.

```matlab
clear functions
run_experiment
```

This numbered directory is self-contained. Its code, required inputs, and outputs are in `code`, `data`, and `output`. No other numbered directory is required. Run only one experiment at a time to avoid MATLAB function-name collisions.

## Inputs

- `data/original_algorithms/fun_III.m`
- `data/original_algorithms/fun_IV.m`

## Primary outputs

- `output/r2_1_noiseless.pdf`
- `output/r2_1_spherical_response.pdf`
- `output/r2_1_positions_response.pdf`

Additional generated files and the execution diary are written into `output`. Existing output files are reference results and are overwritten when rerunning. Historical figure filenames are retained for compatibility. Use the mapping above to identify manuscript figures.

## Interpretation and checks

Position errors use centimeters. Main localization comparisons apply no additional estimator input or output filtering. Supplied robot MAT files contain processed benchmark observations. Their construction includes phase reconstructed from motion-capture geometry and resampled logged residuals. These results do not independently validate raw online phase acquisition. See the package-level DATA_FORMAT.md for provenance and units.

Pooled position RMSE is `sqrt(sum(PosSSE)/sum(PosN))`. Computation times depend on hardware and load. Where present, `data/expected_metrics.csv` is used only after estimation. All `AllStatisticsMatch` entries in `output/numeric_validation.csv` should equal 1. In experiments 07 and 17, all 30 `Matches_To_2dp` entries in `output/Table11_Rerun_Comparison.csv` should equal 1.

`FILES.csv` records SHA-256 hashes of source, documentation, and inputs. The package-level validation tables distinguish checks performed on the source package from checks performed on this English release. Existing `output/USED_CODE.csv` files can contain paths from the machine that generated those results.