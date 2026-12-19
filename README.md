# UWB Single-Anchor Localization Using a Planar Array

MATLAB code and independent reproduction experiments for *Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots*.

## Current implementation

The revised estimator is **mixed-likelihood trajectory optimization with a sliding window (MLTO-SW)**. It jointly fits per-element ranges and ambiguity-resolved reference-relative phase differences using separate mixture likelihoods and a robust second-difference motion penalty.

The maintained reproduction package is [experiments/](experiments/README.md). It contains 17 self-contained experiments with English documentation, input data, reference outputs, and section-to-code mappings. Start there for the revised manuscript results.

This revision replaces the previous root-level scripts, data, and figures with the chapter-organized experiment package. Earlier implementations remain available in Git history. Run the revised experiments using only their own code and data directories.

## Quick start

Use MATLAB R2024b with Statistics and Machine Learning Toolbox. From the repository root, run the distance-sweep example.

```matlab
cd experiments/02_Main_8.5_Distance_Sweep
clear functions
run_experiment
```

To run the complete independent reproduction suite, set Current Folder to `experiments` and run `run_all_experiments`. Outputs are regenerated inside each experiment's `output` directory. Existing reference outputs are overwritten.

## Algorithm entry points

| Component | File inside experiments/02_Main_8.5_Distance_Sweep/code |
| --- | --- |
| MLTO-SW objective and numerical optimizer | `fun_joint_trajectory.m` |
| Sliding-window scheduling and warm starts | `replayMixture` inside `benchmark_manuscript_mixture.m` |
| Framewise covariance-weighted WNLS-LM | `fun_NLS.m` |
| Gaussian-MAP and ablation configuration | `benchmark_manuscript_mixture.m` |

The main MLTO-SW configuration uses a maximum window of 30 samples, an output lag of five samples, mixture observation losses, and motion scale 0.15 cm per sample squared. The code identifier `Mixture-fixed-lag` corresponds to MLTO-SW. `Mixture-causal` denotes the zero-lag ablation. The core optimizer assumes a resolved phase branch. Experiment 01 implements the separate range-initialized wrapped-phase front end.

## Evaluation scope

Main comparisons use identical supplied observations and scoring epochs without additional estimator input or output filtering. The robot benchmark MAT files are processed observations. Their phase inputs were constructed from motion-capture geometry and resampled logged phase residuals. Reproducing these files evaluates the estimators on those supplied inputs and does not independently validate live phase acquisition. See [data provenance](experiments/DATA_FORMAT.md).

Reference pooled position RMSEs for MLTO-SW are 4.31 cm for the distance sweep, 2.24 cm for known-height simulation, 2.58 cm for free-3D simulation, 15.36 cm for the ground-vehicle experiment, and 11.69 cm for the UAV experiment. The lowest-RMSE claim across 27 conditions concerns the main comparison methods. Some UAV ablations have lower RMSE than the full configuration, as reported in Table 11. Computation timings depend on hardware and exclude the five-sample wait.

The revised CRLB analysis uses the full covariance, including shared reference-range error. It does not imply an unconditional matrix ordering of the corrected-range and all-range position bounds. Experiment 08 verifies the stated conditions numerically.

## Resources

- [Experiment and figure/table index](experiments/EXPERIMENT_INDEX.csv)
- [Results to code and data](experiments/RESULTS_TO_CODE_DATA.csv)
- [Response-letter evidence map](experiments/RESPONSE_TO_EXPERIMENT.csv)
- [Algorithm and parameter notes](experiments/ALGORITHMS.md)
- [Validation notes](experiments/VALIDATION.md)
- [Experimental video](https://youtu.be/79L-TbYtbS4)

The original input data and numerical computations are retained. English-release changes translate documentation and comments and add release-level validation and runners.
