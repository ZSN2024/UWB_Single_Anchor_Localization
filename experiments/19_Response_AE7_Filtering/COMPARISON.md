# AE7 supplementary filtering comparison

English | [中文](COMPARISON_zh-CN.md)

## Scope

The main benchmark uses the same inputs and scoring frames for all applicable methods without additional input or output filtering. This supplement assesses sensitivity to adding simple causal filters with fixed parameters. It covers 27 conditions and 176 applicable method-condition combinations. See the [runner](run_experiment.m), [four-configuration implementation](code/compare_four_settings.m) and [solver](code/fun_joint_trajectory.m).

## MLTO-SW position RMSE in cm

| Evaluation | No extra filter | Input only | Output only | Input and output |
|---|---:|---:|---:|---:|
| Distance sweep | 4.31 | 18.92 | 4.31 | 18.93 |
| Known-height simulation | 2.24 | 17.60 | 2.24 | 17.60 |
| Free-3D simulation | 2.58 | 15.86 | 2.58 | 15.86 |
| Ground vehicle | 15.36 | 40.83 | 42.46 | 69.10 |
| UAV | 11.69 | 15.35 | 17.96 | 24.64 |
| Conditions ranked first | 27/27 | 3/27 | 25/27 | 3/27 |

Output smoothing leaves the three pooled simulation results almost unchanged but increases the two robot RMSEs. The ground-vehicle winner becomes WNLS-LM (41.22 cm), and the UAV winners become TA-LA and TA-AGDOA (16.95 cm). Both filters together increase all five pooled MLTO-SW errors. These results must not be presented as unchanged rankings after filtering.

## Why smoothing can increase the error

Smoother coordinates can lag a moving target. RMSE here compares estimates against the reference at the same epoch, with no post-hoc time shift. At steady state, the output filter gain is about 0.999 in simulation, 0.086 on the ground vehicle and 0.068 on the UAV. For a constant-gain first-order filter, the low-frequency delay is approximately (1-K)/K samples: about 0.001, 10.69 and 13.65 samples, respectively. This difference explains why the simulation filter is nearly an identity operation while the robot filters have appreciable lag. These are analytical filter properties, not an experimental decomposition of the observed RMSE increase.

The input filter gain is about 0.095, or 9.51 samples of low-frequency delay. Input filtering also produces temporally correlated residuals and changes their marginal distribution relative to the fixed observation likelihoods. MLTO-SW already exploits temporal continuity through its sliding-window motion penalty. Additional smoothing can therefore trade noise suppression for tracking lag and introduce model mismatch. The experiment establishes the net changes in error; it does not isolate which mechanism contributes most.

## Fixed protocol

- All configurations use the same nine data files, element coordinates, estimator settings and scoring frames. The robot MAT files contain processed range inputs and phase differences reconstructed from motion capture and sampled residuals. This comparison is not a new raw-sensor trial.
- Filter each channel independently with a causal scalar random-walk Kalman filter. Initialize x from the first sample, P=1 and R=1e-4. At every sample, use Ppred=P+Q, K=Ppred/(Ppred+R), x=x+K*(y-x), P=(1-K)*Ppred. Reset per trajectory, layout and method.
- Input Q=1e-6 for ranges and resolved phase differences. This uses the documented simulation setting and applies it uniformly to the stored robot observations as an explicit sensitivity-study choice.
- Output Q=0.1 for simulations, 8e-7 for the ground vehicle and 5e-7 for the UAV. Every estimator in each condition uses the same filter. There is no filter optimization, solver retuning or compensation for temporal lag. These settings do not represent all possible filters.
- Preserve the 30-epoch window and five-epoch output lag. Exclude the final five samples for every method. All pooled errors use sums of squared Euclidean position errors and sample counts. Compare full-coverage methods in pooled tables; per-condition tables list only applicable methods.
- The runner checks all 176 unfiltered RMSEs against the main reference exports within 1e-7 cm. Main benchmark files are unchanged.

## Results and reproduction

- [27-condition ranking overview](CONDITION_RANKS.md).

- [Output-only per-condition errors](output/matched_rmse.csv), [rankings](output/condition_ranks.csv), [pooled errors](output/pooled_rmse.csv).
- [All four configurations per-condition errors](output_four_settings/matched_rmse.csv), [rankings](output_four_settings/condition_ranks.csv), [pooled errors](output_four_settings/pooled_rmse.csv).
- Method keys I-VIII denote TA-RGA, AH-RGA, TA-LA, AH-LA, PCTOA, TA-AGDOA, AH-AGDOA and PCTOA-GDOA. Mixture-slide-window denotes MLTO-SW. BestMethod reports ties. Rank counts the number of strictly smaller errors plus one.
- In MATLAB R2024b with Statistics and Machine Learning Toolbox, run `run_experiment` from this directory for both suites. For only the four-configuration suite use `addpath('code'); run_four_settings`. No external downloads are required.

## Conclusion for the response letter

Under the tested settings, output filtering had little effect on the simulation RMSEs but increased the ground-vehicle and UAV RMSEs; filtering both inputs and outputs increased all five pooled MLTO-SW errors. A causal smoother can delay estimates of a moving target, and input filtering also changes the residual statistics assumed by the fixed estimator. These results support reporting the main comparison without additional filtering and are limited to the tested parameters and trajectories.
