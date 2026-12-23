# Temporal Ambiguity Resolution

## Scope

This is an improved ambiguity-resolution front end for the dedicated Section 8.4 synthetic audit. The primary localization benchmarks and their solver settings are unchanged. The implementation currently takes four coplanar elements, with the reference element at the coordinate origin, and assumes the target is in the positive-height half-space. It has been evaluated on the audit's square array and slow circular motion. Measurements are the only inputs besides known array coordinates, wavelength, and the simulation noise parameters.

## Integer Hypotheses

Let `w(t,i)` denote the principal phase in radians. Temporal unwrapping accumulates the principal increments of consecutive samples into `v(t,i)`. Each candidate has a fixed integer vector `k`, giving

```text
phi_k(t,i) = v(t,i) + 2*pi*k(i)
ell_k(t,i) = wavelength/(2*pi) * phi_k(t,i)
```

Candidate integers are enumerated from the baselines and the first observed phase. Candidates outside the first-sample physical distance-difference bounds with a three-standard-deviation noise allowance are removed. Every retained candidate accumulates a cost over the available observation prefix. Candidates are reconsidered at every scan and are not permanently locked after two scans.

Temporal unwrapping requires consecutive noisy phase changes to remain below pi. It can fail when motion is too fast, samples are lost, or an outlier introduces a cycle slip. The implementation does not yet include cycle-slip recovery or missing-data handling.

## Observation Consistency

For reference range `r` and candidate path differences `ell_i`, exact spherical-wave geometry gives

```text
2*a_i' * x = norm(a_i)^2 + 2*r*ell_i - ell_i^2
```

The range seed uses the median measured range. Only for mixed noise, subtract the simulation mean `8*sqrt(pi/2)+1` cm and a 1.5 cm initial elevation-bias approximation. A planar least-squares map gives horizontal coordinates. Candidate costs include baseline violations, inconsistent planar equations, infeasible horizontal distance and pseudo-Huber range residuals. Gaussian tests set both bias terms to zero and use the configured range and phase standard deviations. The mixed-noise test uses the elevation-dependent bias, a 16 cm range scale and the mixture phase standard deviation.

The phase uncertainty scale is the known main-generator mixture standard deviation. The range residual scale is a fixed 16 cm. These quantities come from the assumed simulation model and are shared across development and held-out seeds. Real sensor use would require separately calibrated noise and bias parameters. The cumulative score is a consistency criterion and is not claimed to be an exact marginalized likelihood or a calibrated posterior probability.

The lowest-cost hypothesis must be unchanged for two consecutive scans. This is a stability gate and does not guarantee a correct branch. The score margin is returned for inspection but is not treated as a probability.

## Position Estimation

At each eligible arrival, the selected integer vector is applied to the latest window of at most 30 observed scans. A geometric phase-based seed initializes the trajectory solver. Warm starts are discarded whenever the integer hypothesis changes. The existing robust second-difference motion penalty is retained. The previous scan's position is released, giving one-scan output lag. Two-scan windows have no second-difference penalty.

Unavailable positions, including the final scan without a subsequent arrival, use the same measured-range-only fallback in every comparison arm. All startup and fallback frames remain in full-track position scores. The phase output for an unavailable temporal correction stays at its principal value. No extra input or output filter is applied.

## Matched Comparisons

The benchmark compares principal phases, the earlier independent range-initialized branch selector, and the new temporal hypotheses. All arms share measured ranges and phases, the geometry-based initialization rule, observation model, motion prior, maximum window size, output lag, and range fallback within each condition. Gaussian tests use diagonal inverse-variance weighting in distance units; mixed tests use the MLTO-SW mixture likelihoods. Availability differs according to the branch-selection rules and is exported explicitly.

Full-track and unwrapped phase RMSE include every frame and pair. Phase errors are computed relative to one unwrapped geometric reference for every arm. Circular phase error is reported separately and stays unchanged under integer-cycle additions. True geometry is used only to generate observations and to score outputs, never to initialize or select the branches.

The eight-seed comparison demonstrates a substantial improvement in the tested setting. Early wrong branches still occur, especially before accumulated measurements distinguish alternative hypotheses. The held-out tests change the noise realization while retaining the trajectory and array. They do not test geometry or motion generalization. No claim of globally maximal improvement is made.
