# Appendix A.9; R2-6; AE3

Table 12: independent Twister seeds 6211 through 6214.

## Run

Use MATLAB R2024b with Statistics and Machine Learning Toolbox. Set Current Folder to this experiment directory and run the following commands.

```matlab
clear functions
run_experiment
```

This numbered directory is self-contained. Its code, required inputs, and outputs are in `code`, `data`, and `output`. No other numbered directory is required. Run only one experiment at a time to avoid MATLAB function-name collisions.

## Inputs

- `data/measurement_simulation_data_9D1_circle.mat`
- `data/measurement_simulation_data_9D1_squar.mat`
- `data/measurement_simulation_data_9D1_triangular.mat`
- `data/measurement_simulation_data_9E_circle.mat`
- `data/measurement_simulation_data_9E_squar.mat`
- `data/measurement_simulation_data_9E_triangular.mat`
- `data/measurement_simulation_data.mat`

## Primary outputs

- `output/Table_12_per_seed.csv`
- `output/Table_12_summary.csv`
- `output/generated_observations/`

Additional generated files and the execution diary are written into `output`. Existing output files are reference results and are overwritten when rerunning. Historical figure filenames are retained for compatibility. Use the mapping above to identify manuscript figures.

## Interpretation and checks

`seed_metrics.csv` contains 300 rows for 25 conditions, four seeds and three methods, including Gaussian-MAP. MLTO-SW has a lower position RMSE than Gaussian-MAP in 99 of 100 matched seed-condition pairs. The exception is seed 6212, the known-height triangular trajectory and array 4, where Gaussian-MAP and MLTO-SW obtain 2.073 and 2.080 cm. MLTO-SW has the lowest pooled RMSE in each experiment family for every seed. `Table_12_per_seed.csv` and `Table_12_summary.csv` contain 36 and 9 rows, respectively.

Position errors use centimeters. Main localization comparisons apply no additional estimator input or output filtering. Supplied robot MAT files contain processed benchmark observations. Their construction includes phase reconstructed from motion-capture geometry and resampled logged residuals. These results do not independently validate raw online phase acquisition. See the package-level DATA_FORMAT.md for provenance and units.

Pooled position RMSE is `sqrt(sum(PosSSE)/sum(PosN))`. Computation times depend on hardware and load. Where present, `data/expected_metrics.csv` is used only after estimation. All `AllStatisticsMatch` entries in `output/numeric_validation.csv` should equal 1. In experiments 07 and 17, all 30 `Matches_To_2dp` entries in `output/Table11_Rerun_Comparison.csv` should equal 1.

`FILES.csv` records SHA-256 hashes of source, documentation, and inputs. The package-level validation tables distinguish checks performed on the source package from checks performed on this English release. Existing `output/USED_CODE.csv` files can contain paths from the machine that generated those results.
