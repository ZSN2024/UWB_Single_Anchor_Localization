<div align="center">

# Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots

**MLSWL: Mixed-Likelihood Sliding-Window Localization**

Shuning Zhang, Liangming Chen, Hong Zhang, Renjing Xu, and Bo Yang

The Hong Kong University of Science and Technology (Guangzhou) | Southern University of Science and Technology | Nanjing University of Information Science and Technology

**English** | [简体中文](README_zh-CN.md)

[Overview](#overview) | [Method](#method) | [Results](#results) | [Quick Start](#quick-start) | [Experiments](#experiments)

MATLAB R2024b | 19 reproduction and sensitivity experiments | Simulation and robot benchmarks

<img src="docs/assets/system_overview.png" alt="Rectangular and triangular UWB array hardware, robot applications, and indoor deployment concepts" width="900">

*Compact planar-array hardware, mobile-robot applications, and deployment concepts from the manuscript.*

</div>

## Overview

A single ultra-wideband (UWB) anchor with a planar antenna array can reduce indoor localization infrastructure. Compact arrays have short baselines, which make some position directions sensitive to measurement error. This project studies joint range and phase-difference localization and provides a reproducible comparison of geometric, linearized, and iterative estimators.

The proposed **MLSWL** estimates a trajectory directly from per-element ranges and ambiguity-resolved phase differences. Exact spherical-wave distances connect position to observations. Separate mixture likelihoods model the two observation types, and a robust second-difference motion penalty couples positions within a sliding window.

### Contributions

- **Array measurement protocol.** The Array Antenna Two-Way Ranging (AATWR) model obtains array observations from one three-packet exchange under reciprocal propagation, comparable array timestamps, and calibrated channel phases. Under those assumptions, the packet count falls from `3n` to `3` for `n` elements. Experiment 11 checks the ideal timing model.
- **Unified benchmark.** Applicable geometric solvers, linearized least-squares estimators, iterative optimizers, WNLS-LM, and Gaussian-MAP share input observations and scoring frames within each condition. The comparison adds no estimator input or output filtering.
- **Sliding-window estimator.** MLSWL combines distinct range and phase likelihoods with robust motion continuity. Its position RMSE is lowest among the main comparison methods in all 27 evaluated conditions, covering three simulation families and two robot experiments.

## Method

For position $\boldsymbol p_i$ and element coordinate $\boldsymbol a_a$, the predicted distance is $r_a(\boldsymbol p_i)=\|\boldsymbol p_i-\boldsymbol a_a\|_2$. With element 1 as the reference, a resolved phase difference represents the path difference $r_1-r_a$.

1. **Prepare observations.** Use calibrated ranges, reference-relative phase differences, and known element coordinates. Main benchmarks assume resolved phase branches. Experiment 01 separately tests temporal phase unwrapping using measured ranges, successive phase increments and known array geometry.
2. **Fit joint observations.** Evaluate range and phase-derived path-difference residuals using separate mixture likelihoods and exact distances, without an intermediate angle-of-arrival estimate.
3. **Exploit motion continuity.** Jointly optimize successive positions with a robust second-difference penalty in an overlapping sliding window.
4. **Report positions.** The reference configuration holds at most 30 samples and reports a position after five later samples. Known-height and free-3D constraints use the same core optimizer.

| Method | Observations | Temporal treatment |
| --- | --- | --- |
| **MLSWL** | Range and resolved phase difference, separate mixture likelihoods | Sliding window with robust motion penalty |
| Gaussian-MAP | Same joint observations, Gaussian observation likelihood | Same window, motion penalty, and output lag |
| WNLS-LM | Covariance-weighted joint range and phase difference | Independent framewise optimization |
| Geometric, linearized, and iterative benchmarks | Model-dependent range, phase, or supplied height | Applicable methods are selected per scenario |

The observation equations use known coordinates directly and support regular and irregular planar layouts. Tested layouts include rectangular, right-angle, equilateral triangular, and irregular quadrilateral arrays. The local CRLB analysis includes shared reference-range error and its full covariance. It is conditional on the specified noise model, a correctly resolved phase branch, and local identifiability.

See [algorithm details and internal identifiers](experiments/ALGORITHMS.md) and [measurement units and provenance](experiments/DATA_FORMAT.md).

## Results

<div align="center">
<img src="docs/assets/benchmark_rmse.png" alt="Pooled position RMSE of WNLS-LM, Gaussian-MAP, and MLSWL across five evaluation families" width="1000">
</div>

**Pooled position RMSE in centimeters. Lower is better.** Values pool squared Euclidean position errors across the common scoring frames before taking the square root.

| Evaluation | WNLS-LM | Gaussian-MAP | **MLSWL** | Reduction vs. Gaussian-MAP |
| --- | ---: | ---: | ---: | ---: |
| Distance sweep | 21.68 | 5.82 | **4.31** | 26.0% |
| Known-height simulation | 9.42 | 2.59 | **2.24** | 13.5% |
| Free-3D simulation | 11.18 | 3.09 | **2.58** | 16.5% |
| Ground-vehicle experiment | 16.30 | 15.69 | **15.36** | 2.1% |
| UAV experiment | 14.57 | 12.40 | **11.69** | 5.7% |

Reductions use the unrounded values in the [pooled results CSV](experiments/07_Main_9.3_Ablation_Table11/output/Table_11_and_AE7_pooled_RMSE.csv). The 27-condition ranking concerns the **main comparison methods**. Some UAV ablation variants outperform the full configuration. The complete method and ablation results remain available in the experiment outputs.

### Robot Experiments

<div align="center">
<img src="docs/assets/real_robot_setup.png" alt="Motion-capture equipment, ground vehicle, UAV, and planar UWB array used in the robot experiments" width="900">
</div>

*Experimental equipment and setup from the manuscript.*

- [Ground-vehicle trajectories and errors](experiments/05_Main_9.1_Ground_Vehicle/output/10A_recorded/r21_figure_11.pdf)
- [UAV trajectories and errors](experiments/06_Main_9.2_UAV/output/10B_recorded/r21_figure_12.pdf)

### Reproducibility Checks

The [validation records](experiments/RELEASE_VALIDATION.csv) document independent MATLAB-process execution. Both complete ablation runs reproduced all **30 Table 11 values** to two decimal places. File-level SHA256 manifests accompany the experiment package.

### Supplementary Filtering Comparison (AE7)

[Experiment 19](experiments/19_Response_AE7_Filtering/COMPARISON.md) compares no additional filtering, input-only filtering, output-only filtering and both filters, with fixed parameters and the same scoring frames. MLSWL ranks first in 27/27 unfiltered conditions, 25/27 with output filtering, and 3/27 with both filters. The supplement reports all ranking changes and explains the possible effect of causal smoothing delay. These results do not change the unfiltered main tables. [Code](experiments/19_Response_AE7_Filtering/run_experiment.m) | [All-condition results](experiments/19_Response_AE7_Filtering/output_four_settings/matched_rmse.csv) | [Pooled results](experiments/19_Response_AE7_Filtering/output_four_settings/pooled_rmse.csv)

Four independent Twister seeds (`6211` through `6214`) additionally cover all 25 main simulation conditions. MLSWL has lower position RMSE than WNLS-LM in all 100 paired condition/seed comparisons. Across the four seeds, its pooled RMSE is **4.87 +/- 0.48 cm**, **2.28 +/- 0.05 cm**, and **2.61 +/- 0.05 cm** for the distance sweep, known-height simulation, and free-3D simulation, respectively. These are mean and sample standard deviation across four runs.

See [validation records](experiments/RELEASE_VALIDATION.csv), [validation procedure](experiments/VALIDATION.md), and [independent-seed experiment](experiments/13_Appendix_A.9_Independent_Seeds/README.md).

## Quick Start

### Requirements

- MATLAB R2024b
- Statistics and Machine Learning Toolbox

Clone the repository in a terminal.

```bash
git clone https://github.com/ZSN2024/UWB_Single_Anchor_Localization.git
cd UWB_Single_Anchor_Localization
```

In MATLAB, set Current Folder to the repository root and run the distance-sweep experiment.

```matlab
cd experiments/02_Main_8.5_Distance_Sweep
clear functions
run_experiment
```

The `output/` directory contains the regenerated figure, CSV metrics, and numerical validation. **Rerunning an experiment overwrites its existing outputs.**

To run all experiments, set MATLAB Current Folder to `experiments/`.

```matlab
run_all_experiments
```

To run a selected subset from that same directory, use `run_all_experiments([1 2 8])`. A subset run replaces `RELEASE_VALIDATION.csv` with records for that selection. Each numbered folder is also self-contained and can run independently.

## Experiments

| Folders | Coverage | Entry point |
| --- | --- | --- |
| 01 | Range-initialized wrapped-phase recovery | [Phase ambiguity](experiments/01_Main_8.4_Phase_Ambiguity/README.md) |
| 02-04 | Distance sweep, known height, and free 3D | [Simulation overview](experiments/README.md#manuscript-order) |
| 05-06 | Ground vehicle and UAV | [Ground vehicle](experiments/05_Main_9.1_Ground_Vehicle/README.md), [UAV](experiments/06_Main_9.2_UAV/README.md) |
| 07 | Complete component ablation | [Ablation study](experiments/07_Main_9.3_Ablation_Table11/README.md) |
| 08-14 | Covariance/CRLB, additional trajectories, AATWR, calibration, independent seeds, and tail errors | [Complete experiment index](experiments/EXPERIMENT_INDEX.csv) |
| 15-17 | Geometry checks, logged phase residuals, and pooled error comparisons | [Evidence mapping](experiments/RESPONSE_TO_EXPERIMENT.csv) |
| 18 | Full-covariance sensitivity | [Covariance experiment](experiments/18_Supplement_Correlated_Covariance/README.md) |
| 19 | Filtering sensitivity in 27 conditions | [AE7 comparison](experiments/19_Response_AE7_Filtering/COMPARISON.md) |

Folder names retain the original appendix numbers for compatibility. Use the [manuscript mapping](experiments/README.md#manuscript-order) for the current appendix numbers.

### Code Entry Points

The following paths are inside `experiments/02_Main_8.5_Distance_Sweep/code/`.

| Component | File or function |
| --- | --- |
| MLSWL objective and optimizer | [`fun_joint_trajectory.m`](experiments/02_Main_8.5_Distance_Sweep/code/fun_joint_trajectory.m) |
| Window scheduling and warm starts | `replayMixture` in [`benchmark_manuscript_mixture.m`](experiments/02_Main_8.5_Distance_Sweep/code/benchmark_manuscript_mixture.m) |
| WNLS-LM | [`fun_NLS.m`](experiments/02_Main_8.5_Distance_Sweep/code/fun_NLS.m) |
| Gaussian-MAP and ablations | [`benchmark_manuscript_mixture.m`](experiments/02_Main_8.5_Distance_Sweep/code/benchmark_manuscript_mixture.m) |

```text
experiments/
  01_Main_8.4_Phase_Ambiguity/
  02_Main_8.5_Distance_Sweep/
    code/                  # Self-contained MATLAB functions
    data/                  # Required observations and reference metrics
    output/                # Figures, result tables, and validation
    run_experiment.m
  ...                      # 17 numbered experiments
  run_all_experiments.m
  EXPERIMENT_INDEX.csv
  RESULTS_TO_CODE_DATA.csv
  RELEASE_VALIDATION.csv
docs/assets/               # Manuscript images and result overview
tools/                     # Release checks and documentation utilities
```

## Scope and Data Provenance

The main comparisons add no estimator input or output filter. The supplied robot benchmark MAT files contain processed observations, including recorded ranges and phase inputs constructed from motion-capture geometry and resampled logged phase residuals. Reproducing these inputs evaluates estimator behavior on the supplied data and does not independently validate raw online phase acquisition. Historical data processing and the estimator comparison stage are described separately in [DATA_FORMAT.md](experiments/DATA_FORMAT.md).

Main trajectory experiments use resolved phase branches. Experiment 01 separately evaluates noisy-range initialization and wrapped-phase recovery. The AATWR timing test is an ideal numerical protocol test. The five-sample output lag and machine-dependent solver runtime must both be considered for deployment. Neither an unconditional CRLB ordering nor broad obstruction robustness is claimed.

## Citation and Contact

The title and author list follow the current manuscript. No publication venue, acceptance status, or DOI is asserted here. A repository citation is provided in [CITATION.bib](CITATION.bib).

```bibtex
@misc{zhang_uwb_planar_array,
  author = {Zhang, Shuning and Chen, Liangming and Zhang, Hong and Xu, Renjing and Yang, Bo},
  title = {Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots},
  howpublished = {Companion code repository},
  url = {https://github.com/ZSN2024/UWB_Single_Anchor_Localization}
}
```

For reproducibility questions, please open a [GitHub issue](https://github.com/ZSN2024/UWB_Single_Anchor_Localization/issues). The manuscript's corresponding author is Liangming Chen (`chenlm6@sustech.edu.cn`).
