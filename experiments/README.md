# Independent Reproduction Experiments

The numbered folders follow the manuscript, its appendices, and the response letter. Each folder contains its own code, required inputs, runner, and output directory. Copying one numbered folder is sufficient to reproduce that experiment.

## Requirements and Execution

Use MATLAB R2024b with Statistics and Machine Learning Toolbox. Set Current Folder to one numbered experiment directory and run the following commands.

```matlab
clear functions
run_experiment
```

Results and the execution log are written into that folder's `output` directory. Machine-dependent execution times may differ. The benchmark uses the measurement inputs supplied in `data` and reruns the estimators without additional input or output filtering.

## Manuscript Order

Use the two-digit experiment ID to locate each folder. Appendix numbers embedded in folder names are retained for path compatibility. The table below and the two CSV indexes use the current manuscript numbering.

| Folder | Manuscript location | Reproduced result |
| --- | --- | --- |
| 01 | Section 8.4 | Temporal phase resolution on complete Gaussian and mixed-noise tracks, Figure 6 |
| 02 | Section 8.5 | Distance sweep, Figure 7 and Table 4 |
| 03 | Section 8.6 | Known-height simulations, Figure 9 and Table 6 |
| 04 | Section 8.7 | Free-3D simulations, Figure 10 and Table 8 |
| 05 | Section 9.1 | Ground-vehicle experiment, Figure 12 and Table 9 |
| 06 | Section 9.2 | UAV experiment, Figure 13 and Table 10 |
| 07 | Section 9.3 | Ablation study, all 30 Table 11 RMSE values |
| 08 | Appendix A.6 | Joint covariance, Fisher information and CRLB checks |
| 09 | Appendix A.10 | Known-height supplementary trajectories, Figures 15 and 16 |
| 10 | Appendix A.11 | Free-3D supplementary trajectories, Figures 17 and 18 |
| 11 | Appendix A.1 | Ideal AATWR timing simulation, also used in R2-5 and AE5 |
| 12 | Appendix A.2 | Phase-offset calibration simulation |
| 13 | Appendix A.9 | Four independent seeds, Table 12 |
| 14 | Appendix A.12 | Tail-error statistics, Table 13 |
| 15 | R2-1 and detailed comment 1 | Noise-free geometry and finite-baseline checks, Figures R1–R3 |
| 16 | R2-6 and detailed comment 6 | Logged phase residuals, Figure R4 and hardware-data audit |
| 17 | AE7 | Pooled RMSE comparison across the five evaluation categories |
| 18 | Supplement F10 | Independent-calibration full-covariance sensitivity |
| 19 | AE7 | [Filtering sensitivity across 27 conditions](19_Response_AE7_Filtering/COMPARISON.md) |

Sections 8.6 and 8.7 reproduce every trajectory contributing to their tables. Folders 09 and 10 also reproduce the supplementary plots independently. Diagrams, photographs, static parameter tables and proofs without numerical experiments do not have artificial reproduction scripts. Appendix A.7 proves Theorem 3 and has no separate experiment. Appendix A.8 describes the solver settings used in the benchmark code.

## Verification

Folders 07 and 17 independently rerun the complete ablation evaluation and check all 30 reported Table 11 values after rounding to 0.01 cm. Inspect `output/Table11_Rerun_Comparison.csv`; every `Matches_To_2dp` entry should equal 1. Pooled RMSE is computed as `sqrt(sum(PosSSE)/sum(PosN))`.

The trajectory-plot experiments also check deterministic error statistics against `data/expected_metrics.csv`. This reference is used only after estimation. Inspect `output/numeric_validation.csv`; every `AllStatisticsMatch` entry should equal 1. Computation-time columns are excluded from these numerical checks.

`SOURCE_VALIDATION.csv` preserves execution checks supplied with the original package. `RELEASE_VALIDATION.csv` records fresh independent MATLAB runs of this English release. Each `FILES.csv` lists the source and input files with SHA256 hashes. `RESULTS_TO_CODE_DATA.csv` provides the section-to-code-to-input-to-output mapping, and `RESPONSE_TO_EXPERIMENT.csv` cross-references the response letter.

## Full Suite and Algorithm Entry Points

Set Current Folder to this package directory and run `run_all_experiments` to execute the 19 experiments in separate MATLAB processes and fresh temporary directories. To select a subset, use an index vector, for example `run_all_experiments([1 2 8])`. Every run records status in `RELEASE_VALIDATION.csv`. Each numbered directory can still be copied and run independently without the suite runner.

Experiment [19](19_Response_AE7_Filtering/COMPARISON.md) supplements the unfiltered main benchmark with fixed-parameter input and output filtering comparisons. It reports all 27 conditions, all applicable main methods and every ranking change. The main comparison remains unfiltered.

The MLSWL core is `code/fun_joint_trajectory.m` in the trajectory experiments. Sliding-window scheduling is implemented by `replayMixture` inside `code/benchmark_manuscript_mixture.m`. See [ALGORITHMS.md](ALGORITHMS.md) for the internal method identifiers, units, and main configuration.

## Input Provenance

The robot benchmark MAT files contain processed observations. Their phase inputs were constructed from motion-capture geometry and resampled logged residuals. Reproducing those files measures estimator performance on the supplied inputs and does not independently validate online raw phase acquisition. The revised comparison adds no estimator input or output filter. Historical preprocessing is distinct from that comparison stage. See [DATA_FORMAT.md](DATA_FORMAT.md) and [VALIDATION.md](VALIDATION.md).
