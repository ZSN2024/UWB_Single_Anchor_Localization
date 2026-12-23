# Section 8.4

Figure 6: full-track wrapped-phase recovery under Gaussian and mixed noise.

## Run

Use MATLAB R2024b with Statistics and Machine Learning Toolbox. Set Current Folder to this experiment directory and run the following commands.

```matlab
clear functions
run_experiment
```

This numbered directory is self-contained. Its code, required inputs, and outputs are in `code`, `data`, and `output`. No other numbered directory is required. Run only one experiment at a time to avoid MATLAB function-name collisions.

## Inputs

The script generates its own synthetic observations.

## Primary outputs

- `output/phase_resolution_full_track.pdf` (current Figure 6)
- `output/gaussian_temporal/gaussian_temporal_comparison.csv`
- `output/temporal_ambiguity_pooled.csv`
- `output/temporal_ambiguity_summary.csv`
- `output/temporal_ambiguity_comparison.pdf`

## Gaussian tests and Figure 6

Figure 6(a,b) uses the 0.5 cm run (pair 1-4 and the xy trajectory); black dashed curves are geometric references. Panels (c,d) use `output/figure6_comparison.csv`. The raw phase differences and unwrapped phase differences series both fuse ranges with phases. The raw ranges series is a per-scan least-squares fit of the four raw ranges alone. Its phase is predicted from fitted distances, not measured. Range-only position RMSE is 28.52, 62.74 and 144.45 cm; predicted phase RMSE is 31.10, 110.97 and 294.49 degrees. Run `addpath('code'); figure6_ranges('output'); report_phase_figure('output')` to recompute the range baseline and redraw the figure. The range-initialized branch selector in the diagnostic tables below is not the raw ranges series.

`run_experiment` reproduces all three noise conditions and Figure 6. For the Gaussian tests alone run `run_gaussian_temporal_experiment`. To redraw the combined figure after updating the tables, run `addpath('code'); report_phase_figure('output')`. The earlier five-lag conditional audit (`phase_audit_summary.csv`, `wrapped_phase_r25_results.pdf`) is retained for comparison only. It is not the source of the current figure.

Both Gaussian cases use Twister seed 25, the same standardized range draws, and the same 6-degree phase noise. Each arm uses the same Gaussian observation covariance in distance units, zero range bias, a robust motion penalty, a maximum of 30 scans, and a one-scan output lag. This diagnostic is not the main mixed-likelihood estimator. The temporal branch scorer uses the configured noise scales without fitting to the trajectory. All 720 positions and 2160 phase pairs count per test. Unavailable positions use range-only estimates; unavailable phases retain the principal value. The original method can accept individual phases without releasing a fused position.

| Range SD (cm) | Branch method | Phase RMSE (deg) | Position RMSE (cm) | Correct cycles | Fused frames |
| ---: | --- | ---: | ---: | ---: | ---: |
| 0.5 | Principal | 279.70 | 135.59 | 855 | 719 |
| 0.5 | Range-initialized | 21.22 | 5.94 | 2153 | 701 |
| 0.5 | Temporal | 12.49 | 1.83 | 2158 | 719 |
| 2 | Principal | 279.70 | 138.22 | 855 | 719 |
| 2 | Range-initialized | 158.91 | 60.17 | 1739 | 138 |
| 2 | Temporal | 22.65 | 8.01 | 2152 | 717 |

The temporal method recovered 1303 and 1297 of the 1305 nonzero cycles. Circular phase RMSE was unchanged (5.935 degrees). The two Gaussian cases share one noise realization; they are not replicated trials. The mixed-noise benchmark below uses eight seeds and the mixture observation model.

## Improved temporal ambiguity resolution

Run `run_temporal_experiment` to reproduce the improved algorithm and matched comparisons without repeating the earlier Gaussian audit. `run_experiment` includes both the earlier audit and this new benchmark. All eight seeds use the unchanged main mixture-noise generator. Seeds 6211--6214 are development seeds. Seeds 6215--6218 are additional held-out noise realizations with the same geometry and motion. Parameters were fixed before running those additional seeds.

The new `code/resolve_phase_temporal.m` maintains several integer-cycle hypotheses, unwraps phase increments over time, and accumulates physical, geometric, and robust ranging consistency costs. A hypothesis must win on two consecutive scans before the previous position is released. No true positions, true phases, or target angle sectors enter this function. `TEMPORAL_ALGORITHM.md` describes the equations, assumptions, and limitations.

| Method | Full-track position RMSE (cm) | Unwrapped phase RMSE (deg) | Correct cycles | Phase-refined coverage |
| --- | ---: | ---: | ---: | ---: |
| Principal phase, before ambiguity resolution | 139.44 | 278.59 | 40.04% | 99.86% |
| Earlier range-initialized two-scan method | 143.27 | 269.10 | 53.30% | 6.41% |
| Temporal integer hypotheses | 22.28 | 47.99 | 98.28% | 99.67% |

These are pooled errors over all 5,760 frames and 17,280 pairs. Every startup error, rejected output, and final-frame fallback remains in the scores. The new method correctly resolves 10,067 of 10,361 nonzero reference cycles. It still makes 297 pair-level cycle errors. The held-out four-seed subset gives 23.78 cm position RMSE and 50.40 degrees phase RMSE, compared with 139.50 cm and 278.53 degrees before ambiguity resolution.

All three arms use the same measurements, positive-height convention, phase-based solver initialization, mixture observation model, 30-scan maximum window, motion penalty, and one-scan output lag. The earlier branch-selection arm retains its availability gate. Range-only fallback is identical across arms. The updated phase-based solver initialization is shared by all three arms, so these position values differ from the earlier `mixed_noise_full_track_summary.csv` protocol. The earlier outputs remain available under their existing filenames.

Phase RMSE here is relative to the same unwrapped geometric phase in every arm. Circular phase RMSE is 8.26 degrees in all three arms because adding integer cycles does not remove measurement noise. There is no extra phase smoothing or position output filter. Startup ambiguity remains significant in some runs, with full-track position RMSE ranging from 4.71 to 45.97 cm. This experiment establishes improvement for the tested slow circular trajectory and four-element square array. It does not establish a global optimum, generalization to other geometries or motion, or raw hardware performance.

`test_phase_temporal` checks deterministic results, preservation modulo 2*pi, causal prefix invariance, and the minimum two-scan confirmation. `report_temporal_ambiguity` independently recomputes summary statistics from the exported frame-level and pair-level records. `output/temporal_clean_validation/` contains an independent rerun in an initially empty directory.

Additional generated files and the execution diary are written into `output`. Existing output files are reference results and are overwritten when rerunning. Historical figure filenames are retained for compatibility. Use the mapping above to identify manuscript figures.

## Interpretation and checks

The additional `mixed_noise_full_track_summary.csv` uses the main simulation noise generator and four seeds. This diagnostic now releases a phase-refined position after two consecutive complete scans (one-scan output lag); the main five-lag estimator settings are unchanged. Missing phase-refined positions use range-only estimates from the corresponding frame. Full-track RMSE therefore describes the combined offline fallback policy, not MLTO-SW alone. The summary reports phase-refined coverage, branch corrections, phase error, matched-frame position RMSE, and full-track position RMSE.

Across seeds 6211--6214, 4,556 of 8,640 phase pairs pass the branch gates. Of these, 2,704 branches are correct and 1,852 are wrong. There are 1,867 correctly resolved nonzero cycles (36.0% of all 5,183 nonzero reference cycles) and 713 cases where an accepted correction changes a correct principal branch into an incorrect branch. Phase-refined position coverage is 6.77% (195/2,880 frames). On those same released frames, pooled position RMSE is 100.07 cm with branch resolution, 141.18 cm with principal phases, and 122.59 cm with range-only positions. Over the complete tracks, the resolved-plus-range-fallback RMSE is 142.66 cm versus 143.84 cm for range-only fallback, a modest improvement. Circular phase RMSE before correction is 8.33 degrees across all pairs. Branch selection does not alter circular error because adding integer cycles preserves phase modulo $2\pi$. Among the correctly selected accepted branches, unwrapped phase RMSE is 8.31 degrees. Across all accepted branches, 40.6% are incorrect, so branch correction is not reliable overall. The phase-refined positions have a one-scan lag, while range fallback uses same-frame observations.

### Branch-selection diagnosis

Run `addpath('code'); audit_phase_sectors('output')` for an additional diagnostic without rerunning the window fits. `phase_sector_diagnosis.csv` records aggregate counts and `phase_sector_details.csv` records each predicted and selected cycle. The noiseless wrap/recover identity passes. The original range-only initializer selects the correct cycle for 49.07%--51.94% of pairs. Longest complete-scan runs are 5, 5, 4 and 5 scans, below the six needed for an output. The original mixture-noise coarse fit omits the positive range mean and elevation bias. An explicitly labeled bias-corrected diagnostic reduces coarse RMSE to 133.13--136.37 cm but leaves cycle accuracy near 49%--52%; one corrected fit reaches its numerical limit. This diagnostic is not a replacement production algorithm.

Using true geometry only as an offline diagnostic prediction control accepts 2,159--2,160 phase pairs per seed with zero incorrect accepted cycles. True geometry is never supplied to the actual range-initialized estimator. These controls locate the primary failure in noisy coarse geometric predictions. The physical and prediction gates do not guarantee correct branches. Two-scan release increases the number of fused positions from zero under the previous six-scan requirement, but does not improve branch-selection reliability.

Position errors use centimeters. Main localization comparisons apply no additional estimator input or output filtering. Supplied robot MAT files contain processed benchmark observations. Their construction includes phase reconstructed from motion-capture geometry and resampled logged residuals. These results do not independently validate raw online phase acquisition. See the package-level DATA_FORMAT.md for provenance and units.

Pooled position RMSE is `sqrt(sum(PosSSE)/sum(PosN))`. Computation times depend on hardware and load. Where present, `data/expected_metrics.csv` is used only after estimation. All `AllStatisticsMatch` entries in `output/numeric_validation.csv` should equal 1. In experiments 07 and 17, all 30 `Matches_To_2dp` entries in `output/Table11_Rerun_Comparison.csv` should equal 1.

`FILES.csv` records SHA-256 hashes of source, documentation, and inputs. The package-level validation tables distinguish checks performed on the source package from checks performed on this English release. Existing `output/USED_CODE.csv` files can contain paths from the machine that generated those results.
