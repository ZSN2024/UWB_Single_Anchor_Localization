# AE7 | Sensitivity to Cartesian output smoothing

English | [中文](README_zh-CN.md)

This standalone supplement compares the main benchmark with and without a causal filter on the estimated Cartesian coordinates. The estimator inputs in this comparison are unchanged. A separate four-configuration comparison is included in [COMPARISON.md](COMPARISON.md), with its own outputs in output_four_settings. This is a sensitivity study, not a reconstruction of an earlier end-to-end pipeline.

## Reproduce

Open this folder in MATLAB R2024b with Statistics and Machine Learning Toolbox and run `run_experiment`. The nine MAT files and five reference CSVs are included. The runner checks all 176 unfiltered method-condition RMSEs against experiments 02-06 within 1e-7 cm before exporting the results. No internet connection or path configuration is required.

## Position RMSE (cm)

| Evaluation | MLTO-SW original | MLTO-SW smoothed | Gaussian-MAP smoothed | WNLS-LM smoothed | Lowest smoothed RMSE among methods covering the group |
|---|---:|---:|---:|---:|---|
| 9C Distance | 4.31 | 4.31 | 5.82 | 21.66 | MLTO-SW 4.31 |
| 9D Known height | 2.24 | 2.24 | 2.59 | 9.41 | MLTO-SW 2.24 |
| 9E Free 3D | 2.58 | 2.58 | 3.09 | 11.16 | MLTO-SW 2.58 |
| 10A Ground vehicle | 15.36 | 42.46 | 42.33 | 41.22 | WNLS-LM 41.22 |
| 10B UAV | 11.69 | 17.96 | 18.61 | 18.68 | TA-LA and TA-AGDOA 16.95 |

MLTO-SW ranked first in 27/27 original conditions and 25/27 after output smoothing. All 25 simulation wins persisted. Both robot rankings changed: MLTO-SW ranked third on each platform, counting the two tied UAV methods separately. These results do not establish invariance to filtering.

## Protocol

- Obtain the main estimates once per condition. Apply a separate scalar random-walk Kalman filter to each output coordinate of each estimator. Reset at the start of each trajectory and layout. Initialize x with the first estimate, P=1 and R=1e-4. At each epoch use Ppred=P+Q, K=Ppred/(Ppred+R), x=x+K*(y-x), P=(1-K)*Ppred. The same settings apply to every method within a condition.
- Use the documented output Q values: 0.1 for simulations, 8e-7 for the ground vehicle and 5e-7 for the UAV. The corresponding steady-state gains are about 0.999, 0.086 and 0.068. The simulation filter therefore changes little, whereas stronger smoothing can introduce motion lag on the robot tracks. We do not retune estimators or shift timestamps to compensate for lag.
- Keep the 30-scan window and five-scan lag for the trajectory solvers. Exclude the final five samples for every method. The distance sweep counts once. Known-height and free-3D simulations each use three trajectories and four layouts. The robot evaluations use 995 and 4115 scored samples. The supplied robot data contain measured ranges and phase differences reconstructed from motion-capture geometry and resampled logged residuals. These are not new hardware trials.
- Compute Euclidean position RMSE. Pool squared errors over all scored frames, then take the square root. Partial-coverage methods are not directly comparable with full-coverage pooled results. Results refer to the supplied tracks only.

## Files

- `run_experiment.m` applies smoothing only after `code/compare.m` returns positions. `code/compare.m` uses the main estimator path from experiment 17.
- `output/matched_rmse.csv`: 176 rows with reference, original and output-smoothed RMSE. Keys I-VIII map to TA-RGA, AH-RGA, TA-LA, AH-LA, PCTOA, TA-AGDOA, AH-AGDOA and PCTOA-GDOA. Mixture-slide-window denotes MLTO-SW.
- `output/condition_ranks.csv`: 27 conditions times two settings. Rank is one plus the number of strictly lower errors. BestMethod includes ties.
- `output/pooled_rmse.csv`: 34 method-group rows. FullCoverage indicates whether a method covers every condition in its group.
