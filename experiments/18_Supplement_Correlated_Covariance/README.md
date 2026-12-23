# Full-Covariance Sensitivity

Run `run_experiment` in this directory with MATLAB R2024b and Statistics and Machine Learning Toolbox. Four seeds and three equicorrelation levels compare diagonal and independently estimated full covariance for framewise WNLS and a sliding-window Gaussian MAP estimator. The existing MLTO-SW mixture model is included as a separate comparator.

Each condition uses 4,000 independent calibration draws and 180 test epochs. Both use synthetic jointly Gaussian range and phase-derived distance errors. Calibration estimates the error mean and covariance, and the mean is subtracted from test observations. This controlled model is not the main mixed-noise generator or an independent hardware calibration. Full covariance enters WNLS through whitening and MAP through an independently implemented joint Gaussian observation term. The window, motion prior, seed and five-sample lag are matched for the windowed comparisons. All methods use the same test observations and scored epochs.

`output/covariance_sensitivity.csv` contains per-seed results, `covariance_summary.csv` summarizes them, `calibration_audit.csv` records covariance conditioning, and `solver_diagnostics.csv` records convergence information. MAT files include calibration and test data for audit. This is a sensitivity study and does not establish a full sensor covariance from separate hardware data.

At correlation 0.8, full-covariance framewise WNLS has large outliers, with a four-seed mean RMSE of 90.86 cm. Finite outputs and local convergence flags do not exclude a poor local solution. The diagonal whitening identity was independently checked numerically. This experiment uses matched synthetic observations and is not evidence that full covariance always improves localization.
