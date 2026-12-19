"""Build README assets from the manuscript setup PDF and validated result CSV.

Optional documentation dependencies: matplotlib and PyMuPDF.
Run from any directory with: python tools/build_readme_figures.py
"""

import csv
from pathlib import Path

import fitz
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "docs" / "assets"
RESULTS = ROOT / "experiments/07_Main_9.3_Ablation_Table11/output/Table_11_and_AE7_pooled_RMSE.csv"
CASES = [
    ("9C", "Distance sweep"),
    ("9D", "Known-height simulation"),
    ("9E", "Free-3D simulation"),
    ("10A", "Ground-vehicle experiment"),
    ("10B", "UAV experiment"),
]
METHODS = [("WNLS-LM", "#7A838C"), ("Gaussian-MAP", "#187F81"), ("MLTO-SW", "#C93C4B")]


def main():
    ASSETS.mkdir(parents=True, exist_ok=True)
    with RESULTS.open(encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.DictReader(stream))
    lookup = {(row["Experiment"], row["Method"]): float(row["RMSE_cm"]) for row in rows}
    plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 12})
    fig, ax = plt.subplots(figsize=(12, 6.4), dpi=160)
    y = np.arange(len(CASES))
    height = 0.22
    for number, (method, color) in enumerate(METHODS):
        values = [lookup[(code, method)] for code, _ in CASES]
        bars = ax.barh(y + (number - 1) * height, values, height=height, label=method, color=color)
        ax.bar_label(bars, labels=[f"{value:.2f}" for value in values], padding=5, fontsize=10)
    ax.set_yticks(y, [label for _, label in CASES])
    ax.invert_yaxis()
    ax.set_xlim(0, 25)
    ax.set_xlabel("Pooled position RMSE (cm) / lower is better", labelpad=12)
    ax.set_title("Joint range and phase-difference localization", loc="left", fontsize=17, pad=46)
    ax.legend(loc="lower left", bbox_to_anchor=(0, 1.015), ncol=3, frameon=False, borderaxespad=0)
    ax.xaxis.grid(True, color="#E3E6E8", linewidth=0.7)
    ax.set_axisbelow(True)
    ax.tick_params(axis="both", length=0, pad=8)
    for spine in ax.spines.values():
        spine.set_visible(False)
    fig.subplots_adjust(left=0.27, right=0.97, top=0.81, bottom=0.13)
    fig.savefig(ASSETS / "benchmark_rmse.png", facecolor="white", metadata={"Software": "matplotlib"})
    plt.close(fig)
    with fitz.open(ASSETS / "real_robot_setup.pdf") as document:
        assert len(document) == 1, "Expected a single manuscript setup figure"
        document[0].get_pixmap(matrix=fitz.Matrix(2.5, 2.5), alpha=False).save(ASSETS / "real_robot_setup.png")
    for code, label in CASES:
        proposed = lookup[(code, "MLTO-SW")]
        gaussian = lookup[(code, "Gaussian-MAP")]
        print(f"{label}: {proposed:.2f} cm, reduction {100 * (1 - proposed / gaussian):.1f}%")


if __name__ == "__main__":
    main()
