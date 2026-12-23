# Data Format and Provenance

## Simulation observations

MAT files contain reference positions `Pr`, array coordinates `A1` through `A4`, ranges `d1` through `d4`, and reference-relative phase differences `dphi1` through `dphi4`. Coordinates, wavelengths, ranges, and position errors use centimeters. Stored main-benchmark phase differences use degrees. The benchmark converts them to radians before calling the trajectory optimizer. The phase at the reference element is zero.

The main simulation experiments load the supplied noisy observations. Experiment 13 regenerates noise with Twister seeds 6211 through 6214 for 25 conditions. The generation model is synthetic and does not establish general non-line-of-sight robustness. Experiment 01 separately wraps synthetic phases and compares principal, range-initialized and temporal estimates. Seed 25 supplies both Gaussian cases; seeds 6211 through 6218 supply the mixed-noise cases. The full noisy cycle is used only for evaluation. Phase errors are in degrees and position errors in centimeters.

## Robot benchmark observations

Robot MAT files contain array coordinates `A`, reference positions `Pr`, ranges `d`, phase differences `dphi`, and `wavelength`. Known-height evaluation also uses `h`. The runners use these saved processed observations directly.

The phase inputs in this benchmark were constructed using motion-capture geometry and resampled residuals from logged phase measurements. They must not be described as unmodified independent live phase measurements. Historical preprocessing random states are not fully recoverable from this package. Loading the supplied MAT files reproduces the estimator inputs used in the comparison. Experiment 16 audits the included raw phase and motion-capture logs, which are distinct from the processed benchmark inputs. The reference trajectory is used to score the reported benchmark and also contributed to its historical phase construction.

No additional estimator input or output filtering is applied in the revised main comparison. This describes the comparison stage and does not mean the supplied data had no historical preprocessing.

## Internal names

| Internal key | Manuscript experiment |
| --- | --- |
| 9C | Section 8.5, distance sweep |
| 9D | Section 8.6, known-height simulation |
| 9E | Section 8.7, free-3D simulation |
| 10A | Section 9.1, ground-vehicle experiment |
| 10B | Section 9.2, UAV experiment |

Historical trajectory keys `circle`, `squar`, and `triangular` mean circular, square, and triangular trajectories. Their spelling and figure filenames are retained to keep existing data references valid.

## Metrics and validation

`table_metrics.csv` includes position squared-error sums `PosSSE` and scored counts `PosN`, with analogous fields for range, azimuth, and elevation. Pooled position RMSE is `sqrt(sum(PosSSE)/sum(PosN))`, using whole-trajectory records with `DistanceBin=0`. Do not average per-condition RMSE values directly.

Azimuth uses the historical method-specific validity mask, excluding estimates or reference points with absolute elevation at least 89 degrees or zero range. `scoring_counts.csv` reports each method's `AzN` and `PosN` by condition. Thus azimuth statistics need not use the same frames across methods. Position RMSE uses the common scoring mask and is unaffected by this azimuth-only exclusion.

`condition_metrics.csv` contains statistics per condition and method. Plotting runs also save per-frame estimates and errors in `estimates_*.mat`. Timing fields such as `ACT_us` depend on the runtime environment and are excluded from deterministic numerical checks.

`expected_metrics.csv` contains archived error statistics and is used only after estimation. Every `AllStatisticsMatch` entry in `numeric_validation.csv` should be 1. Experiments 07 and 17 compare all 30 rounded Table 11 RMSE values in `Table11_Rerun_Comparison.csv`. Every `Matches_To_2dp` entry should be 1.

Experiments 07 and 17 independently execute the same full ablation evaluation. They are separate reproduction entry points for manuscript and response-letter material, not statistically independent hardware trials.

