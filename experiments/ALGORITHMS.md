# Algorithms and Main Configuration

## MLTO-SW

The core implementation is `code/fun_joint_trajectory.m` in the trajectory experiments. It evaluates exact Euclidean distances from each position to each array element. The phase residual uses the reference-relative path difference `r_1 - r_a` and the phase-derived difference `wavelength * phase / (2*pi)`.

Separate range and phase mixtures model their residual distributions. A robust second-difference penalty links successive positions. The numerical routine uses a damped, weighted Gauss-Newton approximation and accepts cost-decreasing updates. Known height reduces each position to two free coordinates. Free-3D estimates are constrained to the selected positive array half-space.

`replayMixture` in `code/benchmark_manuscript_mixture.m` controls the maximum window of 30 observations, warm starts overlapping states, initializes the new state, and emits the position five samples behind the current arrival. Its default observation loss is `mixture`, motion scale is 0.15 cm per sample squared, and the modeled range bias is enabled. `fun_joint_trajectory` alone does not implement window scheduling or phase unwrapping.

These likelihood parameters are matched to the synthetic noise model. They are not universal learned sensor parameters. The range model includes the synthetic elevation-dependent bias unless the corresponding ablation disables it.

## Baselines and identifiers

| Paper name | Internal identifier | Implementation |
| --- | --- | --- |
| MLTO-SW | Mixture-slide-window | replayMixture with mixture observations |
| Gaussian-MAP | Gaussian-MAP | Matched trajectory solver with Gaussian observations |
| WNLS-LM | WNLS-LM | fun_NLS.m |
| TA-RGA | I | fun_I.m |
| AH-RGA | II | fun_II.m |
| TA-LA | III | fun_III.m |
| AH-LA | IV | fun_IV.m |
| PCTOA | V | fun_V.m |
| TA-AGDOA | VI | fun_VI.m |
| AH-AGDOA | VII | fun_VII.m |
| PCTOA-GDOA | VIII | fun_VIII.m |

Only methods applicable to a given geometry and observation setting are evaluated. Gaussian-MAP shares the motion penalty, window, constraints, and output lag with MLTO-SW. `Mixture-causal` is the zero-lag ablation. Other ablations include Huber observations, no motion penalty, and no modeled range bias.

## Phase front end and units

Experiment 01 compares raw phase differences, raw ranges and unwrapped phase differences. `resolve_phase_temporal.m` requires two consecutive wins with cumulative evidence. `benchmark_temporal_ambiguity.m` fits both phase series jointly with ranges. `figure6_ranges.m` uses the range-only mode and predicts phases from the range-only fit. Figure 6 scores every position and pair. The earlier range-initialized branch diagnostic remains separate. Main trajectory experiments assume resolved phase inputs.

The core optimizer takes ranges and positions in centimeters and phase in radians. Main archived `dphi` arrays use degrees and are converted by the benchmark. Samples are assumed uniformly spaced when using the second-difference scale.
