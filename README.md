# UWB Single-Anchor Localization Using Planar Array Antenna

**Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots**

This repository contains the official MATLAB implementation of the above paper (submitted to *The International Journal of Robotics Research*, IJRR). It provides the complete codebase for the positioning models, the six proposed algorithms, the simulation framework, and the real-world (UAV / UGV) experimental data processing pipeline.

> 本仓库为论文《Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots》的配套代码，包含全部定位模型、算法、仿真与实测数据处理代码。

---

## 1. Overview / 项目简介

Indoor localization is a fundamental requirement for autonomous mobile robot navigation. Ultra-Wideband (UWB) **single-anchor arrays** have emerged as a promising solution owing to minimal infrastructure demands and simplified deployment.

This work presents a comprehensive analysis of single-anchor UWB localization models, including the widely adopted **TOA AOA** and **AOA Height** models, and introduces a novel **TOA PDOA** model that bypasses explicit angle computation to reduce systematic errors. From linearization and optimization perspectives, six algorithms are proposed (plus two existing geometric baselines), constituting a systematic solution framework — a Pareto-optimal set across accuracy, robustness, and speed. Extensive simulations under diverse antenna layouts and real-world experiments on both UAVs and UGVs validate the feasibility and cross-platform generality of the framework.

**Main contributions:**

1. **AATWR (Array Antennas Two-Way Ranging)** measurement model — simultaneous multi-antenna distance and phase-difference measurement within a single session, plus a coverage-driven single-anchor-per-room deployment strategy (Section 3 of the paper).
2. **TOA PDOA localization model** — directly maps phase differences to distance differences, eliminating the systematic error caused by the parallelism assumption of angle-based models (Section 4.4; Theorems 1 & 2 prove its strictly lower CRLB than the conventional TOA solution).
3. **Three linearization algorithms** — TOA AOA LA (III), AOA Height LA (IV), PCTOA (V), applicable to *arbitrary irregular* array geometries.
4. **Three iterative optimization algorithms** — TOA AOA AGDOA (VI), AOA Height AGDOA (VII), PCTOA GDOA (VIII), based on phase-consistency cost functions that prioritize high-precision phase measurements.

---

## 2. Algorithms & Code Mapping / 算法与代码对照

All algorithms in Table 2 of the paper are implemented. A uniform interface `fun_*` is provided for each algorithm; the `f*_*` files are the underlying core implementations.

| Paper Algorithm | Name | Type | Code (wrapper / core) |
|---|---|---|---|
| (I) | TOA AOA RGA (Regular Geometric Algorithm) | Geometric baseline | `fun_I.m` / `f1_TOA_AOA_GA.m`, `f1_P.m` |
| (II) | AOA Height RGA | Geometric baseline | `fun_II.m` / `f2_AOA_Height_GA.m`, `f2_P.m` |
| (III) | TOA AOA LA (Linearization Algorithm) | Linearization | `fun_III.m` |
| (IV) | AOA Height LA | Linearization | `fun_IV.m` |
| (V) | PCTOA (Phase-Corrected TOA) | Linearization | `fun_V.m` |
| (VI) | TOA AOA AGDOA (Angle Gradient Descent Optimization Algorithm) | Iterative optimization | `fun_VI.m` / `f3_TOA_AOA_AGDOA.m`, `f3_TOA_AOA_GDOA.m`, `f3_init.m`, `f3_P.m` |
| (VII) | AOA Height AGDOA | Iterative optimization | `fun_VII.m` / `f4_AOA_Height_GDOA.m`, `f5_AOA_Height_AGDOA.m`, `f4_P.m`, `f5_init.m`, `f5_P.m` |
| (VIII) | PCTOA GDOA (Gradient Descent Optimization Algorithm) | Iterative optimization | `fun_VIII.m` / `f6_TOA_PDOA_GDOA.m`, `f6_init.m`, `f6_P.m` |
| — | TOA/AOA FCNN (machine-learning baseline) | Neural network | `fun_IX.m` / `FNN_Net.m`, `caculate_FCNN_input.m`, `FCNN_9C_TOA_AOA.mat` |

**Uniform interface** (most wrappers share the same signature):

```matlab
[P, An] = fun_X(A, [h | d], dphi, mode, wavelength [, limit]);
```

- `A` — antenna element positions (n×3 matrix, cm)
- `d` — distance measurements (TOF-based) to each element
- `dphi` — phase-difference measurements (deg)
- `h` — known tag height relative to the antenna plane (for AOA Height model, cm)
- `mode` — antenna array layout: `1` = 2×2 rectangular, `2` = right-angle, `3` = equilateral triangular, `4` = irregular quadrilateral
- `wavelength` — UWB signal wavelength (cm)
- `limit` — optimization stopping criteria for iterative algorithms
- `P` — estimated 3D position; `An` — estimated angles (α, β)

**Cost functions & helpers:**

| File | Purpose |
|---|---|
| `caculate_f1.m` | f₁(α̂, β̂) phase-consistency cost function of Alg. (VI) (Eq. 22 of the paper) |
| `caculate_f2.m` | Cost function of Alg. (VII) (Eq. 24–25) |
| `caculate_metrics.m` | Evaluation metrics: RMSE / MAE / STD / MAX (Eq. 29) |
| `dtheta.m`, `chazhi.m` | Angle-difference / interpolation helpers used by the optimization loops |
| `pre_filter.m` | Pre-filter (Kalman-style smoothing) for distance & phase measurements |

---

## 3. Experiment Scripts / 实验脚本

All experiments were implemented in **MATLAB 2022b** on a Windows 10 PC with an Intel Core i5-14600KF CPU and 16 GB RAM.

### Simulation experiments (Section 8 of the paper)

| Script | Corresponding paper part | Description |
|---|---|---|
| `experiment_9B.m` | §8.2 noise model | Generates the pure-noise characteristics (biased Gaussian + Rayleigh long-tail + angle-dependent + NLOS noise, Eq. 30) |
| `experiment_9C.m` | §8.3 | Distance-error-scaling experiment & main algorithm comparison (rectangular array) |
| `experiment_9D.m` | §8.4 (Fig. 8/14/15) | Known-height scenarios: circular / square / triangular trajectories × 4 array layouts, Alg. (II)(IV)(VII) |
| `experiment_9E.m` | §8.5 (Fig. 9/16/17) | Normal 3D scenarios: inclined square / vertical circle / horizontal triangular trajectories × 4 array layouts, Alg. (I)(III)(V)(VI)(VIII) |

### Measurement simulation (data generation)

The `*_measurement_Simulation.m` scripts generate the noisy measurement `.mat` files from ground-truth trajectories (using `fun_of_Measurement_Simulation.m` + the noise model in `experiment_9B.m`). Run these first if you want to regenerate the simulation data:

- `experiment_9C_measurement_Simulation.m` → `measurement_simulation_data.mat`
- `experiment_9D1_{Circle,Squar,Triangular}_measurement_Simulation.m` → `measurement_simulation_data_9D1_*.mat`
- `experiment_9E_{Vertical_Circle,Inclined_Squar,Horizontal_Triangular}_measurement_Simulation.m` → `measurement_simulation_data_9E_*.mat`

### Real-world experiments (Section 9 of the paper)

Real data collected indoors with a UWB anchor (equilateral triangular planar array), a UAV, a remote-controlled vehicle, and a motion-capture system for ground truth.

- UGV horizontal motion (known height) → `measurement_data_car.mat` → results `Car_results.mat` (`movie.m` renders the animation)
- UAV 3D motion → `measurement_data_UAV.mat` → results `UAV_results.mat`

The plotting/analysis functions `fun_exp_plot.m` (2D, known height) and `fun_exp_plot_3D.m` (3D) support both simulation (`isreal=0`) and real-data (`isreal=1`) modes and reproduce the trajectory + position/distance/azimuth/elevation error figures of the paper.

### Plotting utilities

`plot_antenna.m`, `plot_buildings.m`, `plot_picture1.m`, `plot_picture3.m`, `plot_surf.m`, `fun_exp_plot.m`, `fun_exp_plot_3D.m`, `movie.m` — figure & video generation used by the paper.

---

## 4. Data Files / 数据文件

| File | Description |
|---|---|
| `measurement_simulation_data.mat` | Simulation data for §8.3 error-scaling experiment |
| `measurement_simulation_data_9D1_{circle,squar,triangular}.mat` | Known-height trajectory simulation data |
| `measurement_simulation_data_9E_{circle,squar,triangular}.mat` | 3D normal-scenario trajectory simulation data |
| `measurement_data.mat`, `measurement_data_car.mat`, `measurement_data_P1.mat`, `measurement_data_UAV.mat` | Real-world measurement data (distance & phase) |
| `Car_results.mat`, `UAV_results.mat`, `result_data.mat` | Real-experiment / simulation results |
| `FCNN_9C_TOA_AOA.mat` | Trained FCNN (TOA/AOA ML baseline) data |
| `1.png` … `24.png`, `fig*.fig`, `fig*.png` | Experiment result figures |
| `*.fig` | MATLAB editable figures |

---

## 5. How to Run / 使用方法

1. Open MATLAB (2022b or newer), set the repository folder as the working directory.
2. (Optional) Regenerate simulation data with the `*_measurement_Simulation.m` scripts.
3. Run the desired experiment script, e.g.:
   ```matlab
   experiment_9C   % basic algorithm comparison
   experiment_9D   % known-height scenarios (Alg. II/IV/VII)
   experiment_9E   % normal 3D scenarios (Alg. I/III/V/VI/VIII)
   ```
4. Each script computes the positions with all applicable algorithms, prints/evaluates the metrics (RMSE/MAE/STD/MAX/ACT) via `caculate_metrics.m`, and plots the results.

---

## 6. Main Results / 主要结果

**Simulation (average over all trajectories):**

- Known-height scenarios: **Alg. (VII) best** — position RMSE ≈ **17.2 cm** (right-angle array), ACT < 1 ms; Alg. (II) fast but regular-array-only.
- Normal 3D scenarios: **Alg. (VIII) best** — position RMSE ≈ **17.8 cm** (equilateral triangle / irregular quadrilateral), ACT < 100 µs; Alg. (V) offers the best accuracy/speed/adaptability trade-off.

**Real-world experiments:**

- UGV horizontal (known height): Alg. (VII) position RMSE ≈ **36.8 cm** vs Alg. (IV) 95.7 cm.
- UAV 3D: Alg. (VIII) position RMSE ≈ **26.1 cm** vs Alg. (III) 58.4 cm.

In general, geometric methods are fast but limited to regular arrays; linearization methods balance accuracy and speed and adapt to arbitrary arrays; iterative optimization methods achieve the top accuracy at the cost of extra computation (still well below 1 ms per fix, satisfying real-time requirements). No single algorithm dominates all metrics — the set forms a Pareto frontier.

---

## 7. Citation / 引用

If you use this code in your research, please cite the paper:

> S. Zhang, L. Chen, H. Zhang, R. Xu, and B. Yang, "Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots," *The International Journal of Robotics Research (IJRR)*, 2026. DOI: 10.1177/ToBeAssigned (under review).

```bibtex
@article{zhang2026singleanchor,
  title   = {Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots},
  author  = {Zhang, Shuning and Chen, Liangming and Zhang, Hong and Xu, Renjing and Yang, Bo},
  journal = {The International Journal of Robotics Research},
  year    = {2026},
  note    = {Under review}
}
```

---

## 8. Contact / 联系

Corresponding author: **Liangming Chen**, School of Automation and Intelligent Manufacturing, Southern University of Science and Technology (SUSTech), Shenzhen, China. Email: chenlm6@sustech.edu.cn
