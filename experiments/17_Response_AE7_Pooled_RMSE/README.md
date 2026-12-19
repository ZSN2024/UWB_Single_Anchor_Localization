# AE7

Pooled RMSE across five evaluation categories.

## Run

Use MATLAB R2024b with Statistics and Machine Learning Toolbox. Set Current Folder to this experiment directory and run the following commands.

```matlab
clear functions
run_experiment
```

This numbered directory is self-contained. Its code, required inputs, and outputs are in `code`, `data`, and `output`. No other numbered directory is required. Run only one experiment at a time to avoid MATLAB function-name collisions.

## Inputs

- `data/measurement_data_car.mat`
- `data/measurement_data_UAV.mat`
- `data/measurement_simulation_data_9D1_circle.mat`
- `data/measurement_simulation_data_9D1_squar.mat`
- `data/measurement_simulation_data_9D1_triangular.mat`
- `data/measurement_simulation_data_9E_circle.mat`
- `data/measurement_simulation_data_9E_squar.mat`
- `data/measurement_simulation_data_9E_triangular.mat`
- `data/measurement_simulation_data.mat`

## Primary outputs

- `output/Table_11_and_AE7_pooled_RMSE.csv`
- `output/Table11_Rerun_Comparison.csv`

Additional generated files and the execution diary are written into `output`. Existing output files are reference results and are overwritten when rerunning. Historical figure filenames are retained for compatibility. Use the mapping above to identify manuscript figures.

## Interpretation and checks

Position errors use centimeters. Main localization comparisons apply no additional estimator input or output filtering. Supplied robot MAT files contain processed benchmark observations. Their construction includes phase reconstructed from motion-capture geometry and resampled logged residuals. These results do not independently validate raw online phase acquisition. See the package-level DATA_FORMAT.md for provenance and units.

Pooled position RMSE is `sqrt(sum(PosSSE)/sum(PosN))`. Computation times depend on hardware and load. Where present, `data/expected_metrics.csv` is used only after estimation. All `AllStatisticsMatch` entries in `output/numeric_validation.csv` should equal 1. In experiments 07 and 17, all 30 `Matches_To_2dp` entries in `output/Table11_Rerun_Comparison.csv` should equal 1.

`FILES.csv` records SHA-256 hashes of source, documentation, and inputs. The package-level validation tables distinguish checks performed on the source package from checks performed on this English release. Existing `output/USED_CODE.csv` files can contain paths from the machine that generated those results.