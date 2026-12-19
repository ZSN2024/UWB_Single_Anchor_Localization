# README Figure Sources

The documentation assets use the current manuscript and the validated experiment outputs. They do not alter numerical experiments.

| Asset | Source |
| --- | --- |
| `system_overview.png` | Current manuscript `n1.png`, system hardware and deployment figure |
| `real_robot_setup.pdf` | Current manuscript `n11.pdf`, experimental equipment and setup |
| `real_robot_setup.png` | Raster rendering of `real_robot_setup.pdf` |
| `benchmark_rmse.png` | Main-method rows from `experiments/07_Main_9.3_Ablation_Table11/output/Table_11_and_AE7_pooled_RMSE.csv` |

Run `python tools/build_readme_figures.py` to regenerate the setup PNG and result chart. The optional documentation tool requires matplotlib, NumPy, and PyMuPDF. MATLAB reproduction does not depend on these Python packages.

The README result table reports pooled position RMSE in centimeters. Percentage reductions use the unrounded source CSV values. The English and Chinese READMEs share the same images and numerical results.
