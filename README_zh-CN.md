<div align="center">

# 面向室内移动机器人的平面阵列天线单基站 UWB 定位系统

**MLSWL：混合似然滑动窗口定位**

Shuning Zhang, Liangming Chen, Hong Zhang, Renjing Xu, Bo Yang

香港科技大学（广州） | 南方科技大学 | 南京信息工程大学

[English](README.md) | **简体中文**

[项目概述](#项目概述) | [方法原理](#方法原理) | [实验结果](#实验结果) | [快速开始](#快速开始) | [实验目录](#实验目录)

MATLAB R2024b | 19 项独立运行验证 | 仿真与机器人实验基准

<img src="docs/assets/system_overview.png" alt="矩形与三角形 UWB 阵列硬件、机器人应用及室内部署示意" width="900">

*正文中的紧凑平面阵列硬件、移动机器人应用及部署示意。*

</div>

## 项目概述

采用平面天线阵列的单基站超宽带（UWB）系统可以简化室内定位基础设施。紧凑阵列的短基线会使某些方向上的位置估计对观测误差敏感。本项目研究联合测距与相位差定位，并提供几何解算、线性化估计和迭代优化算法的可复现对比。

提出的 **MLSWL**（Mixed-Likelihood Sliding-Window Localization）直接利用各阵元的距离及已消歧的相位差估计轨迹。精确球面波距离建立位置与观测之间的联系，两类观测分别采用混合似然建模，并通过鲁棒二阶差分运动惩罚在滑动窗口中关联连续位置。

### 主要贡献

- **阵列测量协议。** 阵列天线双向测距（AATWR）模型在传播互易、阵列接收时间戳可比及通道相位已标定的条件下，通过一次三包交换获得阵列观测。在这些假设下，`n` 个阵元所需的空中数据包数由 `3n` 减少至 `3`。实验 11 检查理想时序模型。
- **统一评估基准。** 在每个条件下，可用的几何算法、线性化最小二乘算法、迭代优化算法以及 WNLS-LM 和 Gaussian-MAP 使用相同观测和评分帧。对比阶段不额外施加求解器输入或输出滤波。
- **滑动窗口估计。** MLSWL 将独立建模的距离与相位混合似然和鲁棒运动连续性结合。在三类仿真和两项机器人实验组成的全部 27 个评估条件中，MLSWL 的位置 RMSE 均低于主要对比方法。

## 方法原理

对于位置 $\boldsymbol p_i$ 与阵元坐标 $\boldsymbol a_a$，预测距离为 $r_a(\boldsymbol p_i)=\|\boldsymbol p_i-\boldsymbol a_a\|_2$。以阵元 1 为参考，已消歧的相位差对应路径差 $r_1-r_a$。

1. **准备观测。** 输入标定后的距离、参考阵元相对相位差和已知阵元坐标。主对比实验假定相位分支已确定。实验 01 单独测试仅使用带噪测距初始化的相位分支选择。
2. **联合观测拟合。** 利用精确距离构造测距残差和相位换算路径差残差，分别采用混合似然，无需中间到达角估计。
3. **利用运动连续性。** 通过鲁棒二阶差分惩罚，在重叠滑动窗口中联合优化连续位置。
4. **输出位置。** 参考配置最多保留 30 个样本，使用后续 5 个样本后输出相应位置。已知高度和自由三维情形使用同一个核心优化器。

| 方法 | 观测模型 | 时间维度处理 |
| --- | --- | --- |
| **MLSWL** | 测距和已消歧相位差分别采用混合似然 | 滑动窗口及鲁棒运动惩罚 |
| Gaussian-MAP | 相同的联合观测，采用高斯观测似然 | 相同窗口、运动惩罚及输出延迟 |
| WNLS-LM | 协方差加权的联合测距与相位差 | 逐帧独立优化 |
| 几何、线性化与迭代基准 | 各模型对应的距离、相位或给定高度 | 按场景选择适用算法 |

观测方程直接使用已知阵元坐标，支持规则和不规则平面阵列。测试布局包括矩形、直角形、等边三角形和不规则四边形。局部 CRLB 分析包含共享参考测距误差及完整协方差，其结论以指定噪声模型、正确相位分支和局部可辨识性为条件。

详见[算法细节及内部标识](experiments/ALGORITHMS.md)和[观测单位与数据来源](experiments/DATA_FORMAT.md)。

## 实验结果

<div align="center">
<img src="docs/assets/benchmark_rmse.png" alt="WNLS-LM、Gaussian-MAP 和 MLSWL 在五类评估中的汇总位置 RMSE" width="1000">
</div>

**汇总位置 RMSE，单位为厘米，越低越好。** 对相同评分帧的欧氏位置误差平方汇总后，再计算平方根。

| 评估场景 | WNLS-LM | Gaussian-MAP | **MLSWL** | 相对 Gaussian-MAP 的降低比例 |
| --- | ---: | ---: | ---: | ---: |
| 距离扫描 | 21.68 | 5.82 | **4.31** | 26.0% |
| 已知高度仿真 | 9.42 | 2.59 | **2.24** | 13.5% |
| 自由三维仿真 | 11.18 | 3.09 | **2.58** | 16.5% |
| 地面车实验 | 16.30 | 15.69 | **15.36** | 2.1% |
| 无人机实验 | 14.57 | 12.40 | **11.69** | 5.7% |

降低比例根据[汇总结果 CSV](experiments/07_Main_9.3_Ablation_Table11/output/Table_11_and_AE7_pooled_RMSE.csv)中未四舍五入的数值计算。27 个条件下的排名仅针对**主要对比方法**。部分无人机消融变体优于完整配置，实验输出保留了完整算法及消融结果。

### 机器人实验

<div align="center">
<img src="docs/assets/real_robot_setup.png" alt="机器人实验中的动捕设备、地面车、无人机及平面 UWB 阵列" width="900">
</div>

*正文中的实验设备与环境。*

- [地面车轨迹与误差](experiments/05_Main_9.1_Ground_Vehicle/output/10A_recorded/r21_figure_11.pdf)
- [无人机轨迹与误差](experiments/06_Main_9.2_UAV/output/10B_recorded/r21_figure_12.pdf)

### 可复现性检查

全部 **19 项实验**已在独立 MATLAB 进程中重新运行通过。两次完整消融运行均复现了**表 11 的全部 30 项数值**，精确至小数点后两位。实验包附有文件级 SHA256 校验清单。

另外，采用四个独立 Twister 种子（`6211` 至 `6214`）覆盖全部 25 个主仿真条件。在 100 组条件与种子的配对比较中，MLSWL 的位置 RMSE 均低于 WNLS-LM。四个种子下，距离扫描、已知高度仿真和自由三维仿真的汇总 RMSE 分别为 **4.87 ± 0.48 cm**、**2.28 ± 0.05 cm** 和 **2.61 ± 0.05 cm**，均为四次运行的均值与样本标准差。

详见[运行记录](experiments/RELEASE_VALIDATION.csv)、[验证流程](experiments/VALIDATION.md)和[独立种子实验](experiments/13_Appendix_A.9_Independent_Seeds/README.md)。

## 快速开始

### 环境要求

- MATLAB R2024b
- Statistics and Machine Learning Toolbox

在终端克隆仓库。

```bash
git clone https://github.com/ZSN2024/UWB_Single_Anchor_Localization.git
cd UWB_Single_Anchor_Localization
```

在 MATLAB 中将当前目录设为仓库根目录，然后运行距离扫描实验。

```matlab
cd experiments/02_Main_8.5_Distance_Sweep
clear functions
run_experiment
```

重新生成的图片、CSV 指标和数值校验结果位于 `output/`。**重新运行会覆盖对应实验已有的输出。**

若运行全部实验，将 MATLAB 当前目录设为 `experiments/`。

```matlab
run_all_experiments
```

在同一目录下使用 `run_all_experiments([1 2 8])` 可运行指定子集。子集运行会用所选实验的记录替换 `RELEASE_VALIDATION.csv`。每个编号文件夹也都可以独立复制和运行。

## 实验目录

| 文件夹编号 | 内容 | 入口 |
| --- | --- | --- |
| 01 | 测距初始化的包裹相位恢复 | [相位模糊实验](experiments/01_Main_8.4_Phase_Ambiguity/README.md) |
| 02-04 | 距离扫描、已知高度与自由三维 | [仿真目录](experiments/README.md#manuscript-order) |
| 05-06 | 地面车与无人机 | [地面车](experiments/05_Main_9.1_Ground_Vehicle/README.md)、[无人机](experiments/06_Main_9.2_UAV/README.md) |
| 07 | 完整模块消融 | [消融实验](experiments/07_Main_9.3_Ablation_Table11/README.md) |
| 08-14 | 协方差与 CRLB、补充轨迹、AATWR、标定、独立种子及尾部误差 | [完整实验索引](experiments/EXPERIMENT_INDEX.csv) |
| 15-17 | 几何检查、记录相位残差及汇总误差对比 | [支撑材料对应表](experiments/RESPONSE_TO_EXPERIMENT.csv) |
| 18 | 完整协方差敏感性分析 | [协方差实验](experiments/18_Supplement_Correlated_Covariance/README.md) |
| 19 | 27 个条件下的滤波敏感性分析 | [AE7 滤波对比](experiments/19_Response_AE7_Filtering/COMPARISON_zh-CN.md) |

为保持路径兼容，文件夹名称保留原附录编号。请按[论文与实验对照表](experiments/README.md#manuscript-order)查阅最新附录编号。

### 代码入口

以下路径位于 `experiments/02_Main_8.5_Distance_Sweep/code/`。

| 功能 | 文件或函数 |
| --- | --- |
| MLSWL 目标函数与优化器 | [`fun_joint_trajectory.m`](experiments/02_Main_8.5_Distance_Sweep/code/fun_joint_trajectory.m) |
| 窗口调度与热启动 | [`benchmark_manuscript_mixture.m`](experiments/02_Main_8.5_Distance_Sweep/code/benchmark_manuscript_mixture.m) 中的 `replayMixture` |
| WNLS-LM | [`fun_NLS.m`](experiments/02_Main_8.5_Distance_Sweep/code/fun_NLS.m) |
| Gaussian-MAP 与消融配置 | [`benchmark_manuscript_mixture.m`](experiments/02_Main_8.5_Distance_Sweep/code/benchmark_manuscript_mixture.m) |

```text
experiments/
  01_Main_8.4_Phase_Ambiguity/
  02_Main_8.5_Distance_Sweep/
    code/                  # 独立 MATLAB 函数
    data/                  # 必要观测及参考指标
    output/                # 图片、结果表和验证记录
    run_experiment.m
  ...                      # 共 19 个编号实验
  run_all_experiments.m
  EXPERIMENT_INDEX.csv
  RESULTS_TO_CODE_DATA.csv
  RELEASE_VALIDATION.csv
docs/assets/               # 正文图片与结果概览
tools/                     # 发布检查及文档工具
```

## 适用范围与数据来源

主对比阶段不额外施加求解器输入或输出滤波。机器人基准 MAT 文件包含处理后的观测，其中距离来自记录数据，相位输入由动捕几何和重采样的记录相位残差构建。复现这些输入可以评估求解器在所提供数据上的表现，不能据此独立验证原始在线相位采集。历史数据处理与求解器对比阶段在 [DATA_FORMAT.md](experiments/DATA_FORMAT.md) 中分别说明。

主轨迹实验使用已确定分支的相位。实验 01 单独评估利用测距、连续相位增量和阵列几何的时序相位消歧。AATWR 时序测试属于理想协议数值验证。部署时需同时考虑五样本输出延迟和依赖硬件的求解耗时。项目不主张无条件的 CRLB 大小关系或广泛遮挡条件下的鲁棒性。

## AE7 补充滤波对比

[中文实验说明](experiments/19_Response_AE7_Filtering/README_zh-CN.md) | [中文四配置对比](experiments/19_Response_AE7_Filtering/COMPARISON_zh-CN.md) | [中文 27 条件排名](experiments/19_Response_AE7_Filtering/CONDITION_RANKS_zh-CN.md)

[实验 19](experiments/19_Response_AE7_Filtering/COMPARISON.md) 在相同输入及评分帧下，比较无额外滤波、仅输入滤波、仅输出滤波和输入输出同时滤波。MLSWL 获得第一名的条件数分别为 27、3、25 和 3（共 27 个条件）。文档列出了全部排名变化及可能的因果滤波滞后影响，不改变正文的无额外滤波主表。[代码](experiments/19_Response_AE7_Filtering/run_experiment.m) | [各条件结果](experiments/19_Response_AE7_Filtering/output_four_settings/matched_rmse.csv) | [汇总结果](experiments/19_Response_AE7_Filtering/output_four_settings/pooled_rmse.csv)

## 引用与联系

题目与作者名单以当前正文为准。此处不声明发表期刊、录用状态或 DOI。[CITATION.bib](CITATION.bib) 提供仓库引用条目。

```bibtex
@misc{zhang_uwb_planar_array,
  author = {Zhang, Shuning and Chen, Liangming and Zhang, Hong and Xu, Renjing and Yang, Bo},
  title = {Single-Anchor UWB Localization System Using Planar Array Antenna for Indoor Mobile Robots},
  howpublished = {Companion code repository},
  url = {https://github.com/ZSN2024/UWB_Single_Anchor_Localization}
}
```

复现问题可通过 [GitHub issue](https://github.com/ZSN2024/UWB_Single_Anchor_Localization/issues) 反馈。正文通讯作者为 Liangming Chen（`chenlm6@sustech.edu.cn`）。
