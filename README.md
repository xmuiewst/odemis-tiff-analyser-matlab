# odemis-tiff-analyser-matlab

MATLAB 应用：读取、浏览、分析并回写 **ODEMIS / Delmic SPARC** 阴极发光（CL）光谱 TIFF 文件。

**已用 Odemis Viewer 3.4.1 验证往返**：本工具导出的 OME-TIFF 能被 Odemis Viewer 正常打开；四图像 OME-XML、IFD 映射、逐页分辨率、物理像素尺寸、instrument 块与 `ExtraSettings` 均按原采集逐页复现。

**版本 1.0** · 已通过完整回归测试 · 静态检查 136 个文件 0 告警 · 代码 0 注释

[中文文档](#中文文档) · [English](#english)

---

<a id="中文文档"></a>
## 中文文档

### 1. 这是什么

ODEMIS 把一次 CL 采集写成多页 OME-TIFF：一张合成预览图、一张 SEM 巡视图、一张并发图，然后每个波长 bin 一页。**波长轴不在普通 TIFF 标签里**，而在第 0 页 `ImageDescription` 的 OME-XML 中，以每个 `Channel` 一个 `EmissionWavelength` 的形式存放。

本工具做的四件事：

1. 正确解析该结构并还原波长轴（含非均匀 bin 间距）
2. 逐像素映射分析（7 种映射 + 3 种半高宽算法）
3. 光谱多峰拟合、去噪、温度/电压依赖拟合
4. 导出图片、数据、报告，以及能被 ODEMIS 重新打开的 OME-TIFF

### 2. 系统要求

- MATLAB **R2020b 或更新**（开发与验证环境为 **R2025b**）
- Image Processing Toolbox（`imfinfo`、`imread`、`imresize`、`im2uint8`）
- Statistics and Machine Learning Toolbox（`prctile`）

OME-XML 解析器为自包含实现，**不需要** Bioinformatics Toolbox。Savitzky-Golay 与 PCA 去噪也是自实现，不需要 Signal Processing Toolbox。

### 3. 快速开始

```matlab
addpath('路径/odemis-tiff-analyser-matlab')
Odemis_Tiff_Analyser
```

最短操作路径：

```
① 主图下方 [ImportTIFF]          选文件
② 右侧拖 Min/Max WL              定积分波段
③ 主图下方点 [Intensity] 等        换映射
④ 右侧 [Select ROI] → 主图点两角
⑤ ROI 图下方点 [FWHM ▼]           看半高宽
⑥ 点右下光谱图                     进入拟合并自动跟随像素
```

### 4. 界面布局

```
┌──────────────────────┬──────────────────────┬──────────────────┐
│ ① 主图               │ ② 像素光谱            │ ⑤ 右侧控制面板    │
│   ↑点这里选像素        │   ↑点这里切换拟合模式   │                  │
│ [7个映射按钮][FWHM ▼] │                      │  Display Mode ▼  │
│ [Color ▼][Import][Exp]│ [Export ▼]           │  Smoothing ▼     │
├──────────────────────┼──────────────────────┼──────────────────┤
│ ③ ROI 图             │ ④ ROI 光谱            │  Denoise ▼       │
│   ↑点这里选ROI像素/线扫 │   ↑点这里切换拟合模式   │  Min/Max WL ════ │
│ [7个映射按钮][FWHM ▼] │                      │  [Select ROI]    │
│ [Color ▼][Exp ▼]     │ [Export ▼]           │  Analysis ▼ Open │
└──────────────────────┴──────────────────────┴──────────────────┘
⑥ 状态栏（最底部，显示当前状态、警告与未标定提示）
```

### 5. 控件详解

#### 5.1 七种映射按钮（主图和 ROI 图下方各一套，四组状态完全独立）

| 按钮 | 算什么 | 典型用途 |
| --- | --- | --- |
| `Intensity` | 滑块波段内的光谱积分 | 常规 CL 强度分布 |
| `Peak WL` | 每个像素峰值所在波长 | 看发光峰位空间漂移 |
| `Peak Int` | 每个像素最大计数（全谱） | 发光强弱，不受波段影响 |
| `Centroid` | 加权平均波长 `Σ(λ·I)/ΣI` | 峰宽或有肩时比 Peak WL 稳 |
| `Ratio` | 两段波段强度之比 | 成分/应变的空间梯度 |
| `Integ` | **全波段**积分（固定全谱） | 与 Intensity 区分：不受滑块影响 |
| `R2` | 单峰高斯拟合优度 0–1 | **判断其它映射是否可信** |

容易混的两对：

- `Intensity` vs `Integ`：前者只算滑块区间，后者永远算全部波长
- `Peak WL` vs `Centroid`：前者只认最高点（噪声会跳变），后者用整条谱的重心。双峰谱（380 与 505 nm，强度 1:2）时 Peak WL 给 505 nm，Centroid 给约 463 nm

`Ratio` 默认把你滑块设的区间**对半分**：设 400–600 则算 `sum(400–500) / sum(500–600)`。值 >1 表示短波侧强（偏蓝紫），<1 表示长波侧强（偏红）。

#### 5.2 `FWHM ▼` 下拉（三种算法）

| 算法 | 怎么算 | 速度 | 何时用 |
| --- | --- | --- | --- |
| FWHM half-max | 找半高两侧交叉位置 | 瞬时 | **首选**，不假设线型 |
| FWHM Gaussian | 逐像素高斯拟合 | ~0.4 ms/像素 | 需要严格宽度 |
| FWHM Lorentzian | 逐像素洛伦兹拟合 | ~0.4 ms/像素 | 洛伦兹线型 |

三种都自动剔除物理上不成立的拟合：**宽度超过光谱窗口一半**、或 **R² < 0.4** 判为无效（图上显示 0）。

实测剔除效果（6kV 数据，光谱窗口 431 nm）：

| 映射 | 修复前最大 FWHM | 修复后 |
| --- | --- | --- |
| FWHM Gaussian | 300.6 nm | 60.9 nm |
| FWHM Lorentzian | 418.1 nm | 57.6 nm |

#### 5.3 `Color ▼` 颜色轴（与映射类型解耦）

| 选项 | 用途 |
| --- | --- |
| Visible (380-780) | **仅配 `Peak WL` 有意义**。物理真彩：短波紫、长波红 |
| Parula / Turbo / Jet / HSV / Gray / Hot / Bone | 任意映射通用 |

可见光模式下超出 380–780 nm 的像素不会被静默压平：色图下方追加 **UV 端色带**（黑→品红，16 级）、上方追加 **IR 端色带**（暗红→棕，16 级），端带内颜色仍随波长渐变，所以 296 nm 与 379 nm 显示为不同颜色。标题与状态栏会报告越界像素数与实际跨度。

#### 5.4 `Export ▼` 导出下拉

| 主图 / ROI 图 | 光谱图 |
| --- | --- |
| `-- Export --`（占位） | `-- Export --`（占位） |
| `Image or data...` → PNG/JPG/FIG/MAT/XLSX/PDF/EPS/SVG | `Image...` → 光谱图存图片 |
| `ODEMIS OME-TIFF...` → **完整四图像，ODEMIS 可打开** | `Excel...` → 曲线数据存表格 |
| `Cropped TIFF...` → 仅 ROI 的裁剪立方体，轻量 | |

导出下拉每次执行后会自动回到 `-- Export --`，所以**可以连续重复选择同一格式**。

`image...` 导出的是**坐标轴内容本身**（PNG / TIFF / JPEG / PDF 矢量 / EMF 矢量），300 dpi，不含按钮、下拉框等界面元素。

**两种 TIFF 导出的区别**：

| | `ODEMIS OME-TIFF` | `cropped TIFF` |
| --- | --- | --- |
| 页结构 | 4 图像 1027 页（预览 + 巡视图 + 并发图 + 光谱） | 只有光谱页 |
| ODEMIS 兼容 | **是**，已用 Odemis Viewer 3.4.1 验证 | 否 |
| 保留 SEM 图层 | 是 | 否 |
| 体积（6kV 75×75） | 整幅 8.07 MB / ROI 2.34 MB | ROI 仅 2.42 MB → 无 SEM 页更小 |
| 用途 | 交给 ODEMIS 或长期归档 | 快速取出 ROI 数据 |

`ODEMIS OME-TIFF` 在有 ROI 时导出该 ROI，无 ROI 时导出整幅，两者都保留完整的四图像结构与 EmissionWavelength。`cropped TIFF` 只写 ROI 内的光谱页，波长轴放在精简 OME-XML 里，本工具能重新导入（实测像素数据零偏差）。

#### 5.5 主图的两种视图与坐标网格

主图会显示两类内容，**像素网格不同**，软件据此决定哪些操作可用：

| 主图内容 | 像素网格 | 能点选像素 | 能画 ROI 框 |
| --- | --- | --- | --- |
| 任意映射（7 按钮） | 光谱网格（如 75×75） | 是 | 是 |
| Display = CL Band Intensity | 光谱网格 | 是 | 是 |
| Display = SEM Survey / Concurrent / Preview | SEM 图像像素（如 512×384） | 否 | 否 |

显示 SEM 类图层时状态栏提示 `different pixel grid; pixel picking and ROI overlay disabled`，此时点图不会改光谱、ROI 框不显示、色标按该图层自身数值范围重设。在 SEM 视图下点 `Select ROI` 或 `Line Scan` 会自动切回映射视图再让你框选。

**导入新文件会清空已有 ROI**：不同采集的空间网格可能不同（75×75 与 100×100、512×384 等），沿用旧坐标没有物理意义。导入完成后会提示 "Any previous ROI was cleared"。另外所有 ROI 坐标都会被**钳制到图像范围内**，残留在边界外的 ROI 不会导致报错，而是按有效部分显示。

映射视图与原始图层视图**各自记住对方的设置**：来回切换不会丢掉映射类型或颜色轴。

#### 5.6 右侧控制面板

| 控件 | 作用 |
| --- | --- |
| `Display Mode ▼` | 主图显示哪个图层：CL 波段积分 / SEM 巡视图 / 并发图 / RGB 预览 |
| `Smoothing ▼` | Hann 窗平滑（None / 5 / 9 / 15 / 25 点）。作用于**显示的光谱曲线**和 **FWHM / R2 拟合**，不影响 Intensity、Peak WL、Centroid 等统计量 |
| `Denoise ▼` | 对**工作副本**去噪（SG 11/21 点、PCA 4/8/16 主成分），原始数据不动 |
| `Min / Max WL` | 积分波段滑块，导入后自动设为文件实际范围。**拖动过程中实时更新**主图和 ROI 图上依赖波段的映射，不弹进度条，实测 13–17 帧/秒 |
| `Select ROI` | 进入框选模式，然后在**主图**上点两个对角点 |
| `Analysis ▼` + `Open` | 线扫 / ROI 平均光谱 / 趋势拟合面板 |
| `Export ▼` + `Export` | 分析报告 xlsx / 光谱立方体 mat-h5 / 出版级图 |

**平滑（Smoothing）作用在哪**：只影响两处——右上/右下**光谱曲线的显示**，以及 **FWHM 与 R2 的逐像素拟合**。它**不改变** `Intensity`、`Peak WL`、`Peak Int`、`Centroid`、`Integ` 这些统计量，所以在这些映射图上看不出变化是正常的。切到 `FWHM` 映射再调平滑，才能看到差异。

**降噪（Denoise）作用在哪**：作用于整个**工作副本**，之后的光谱曲线、所有映射、拟合都基于去噪后的数据；原始数据保留在 `simulationData` 里，可随时切回 Off。降噪完成时状态栏会给出量化反馈，例如：

> Denoise SG 11 pt: mean change 3.19 counts, max 1270, 87.9% of samples altered

**处理后可对比**：当开启平滑或降噪时，光谱图会额外叠加一条灰色点线显示**原始未处理曲线**，图例标为 `Raw (before processing)`，处理后曲线标为 `Processed`，标题后缀标出 `| smoothed N pt` 与 `| denoised`。

波段变化时只有**依赖波段**的映射会重算（`Intensity`、`Ratio`、raw 视图的 CL 波段图）；`Peak WL`、`FWHM`、`Centroid`、`Integ`、`R2` 完全不重算，所以拖动不卡。像素数超过 30000 的大图不做实时刷新，松手后更新。

### 6. 指标含义速查

下面把界面上出现的每个数字都解释清楚：算什么、什么单位、物理含义、怎么判断好坏。

#### 6.1 强度类

| 指标 | 定义 | 单位 | 说明 |
| --- | --- | --- | --- |
| **Intensity** | `Σ I(λ)`，λ 取滑块区间 | counts（无量纲计数） | 区间的总发光量。跟随滑块变化 |
| **Peak Int** | `max I(λ)`，λ 取全谱 | counts | 单点最高值。不随滑块变化 |
| **Integ** | `Σ I(λ)`，λ 取**全谱** | counts | 总发光量，与 Intensity 的区别只在积分范围 |
| **Ratio** | `Σ I(λ∈A) / Σ I(λ∈B)` | 无量纲 | 两段强度之比。A/B 由滑块区间对半分 |

**counts 是什么**：探测器（PMT 或 CCD）在积分时间内累计的光子计数，是**相对量**，没有绝对物理单位。同一次采集中可以横向比较，跨采集比较需要归一化（比如除以束流、积分时间或全谱总量）。

**为什么 Ratio 比 Intensity 更可靠**：Intensity 同时受发光效率、样品厚度、表面形貌、照明不均影响；Ratio 是同一个像素内两个波段的比值，这些共模因素大部分抵消，所以更能反映**成分/应变**这类本征变化。

#### 6.2 波长类

| 指标 | 定义 | 单位 | 说明 |
| --- | --- | --- | --- |
| **Peak WL** | `argmax_λ I(λ)` | nm | 最高点所在波长。只看一个点，噪声敏感 |
| **Centroid** | `Σ(λ·I(λ)) / Σ I(λ)` | nm | 整条谱的重心。峰宽/有肩/双峰时更稳 |
| **Peak Channel** | `argmax_n I(n)` | 通道序号 | AR 数据专用，因为无波长标定 |

**峰值波长换算能量**：`E(eV) = 1239.84 / λ(nm)`。例如 380.6 nm → 3.257 eV。

**Peak WL 与 Centroid 差多少算正常**：对称单峰时两者几乎相等（差 < 1 nm）。差异大说明峰不对称或有多峰成分——差值本身就是有用的信息。

#### 6.3 峰形类

| 指标 | 定义 | 单位 | 说明 |
| --- | --- | --- | --- |
| **FWHM** | 峰高一半处的全宽 `λ_high − λ_low` | nm | 谱线展宽。越窄说明能量分布越集中 |
| **Amplitude** | 拟合峰的幅度 | counts | 峰高（相对基线） |
| **Area** | 拟合峰的积分面积 | counts·nm | 峰的总强度，`≈ amplitude × FWHM × 1.0645`（高斯） |
| **Baseline** | 拟合的常数本底 | counts | 峰下方的平坦底，取光谱两端百分位估计 |

**FWHM 的物理意义**：反映发光峰的能量展宽，来源包括：

- 本征线宽（低温下很窄，室温下由声子展宽主导）
- 合金组分起伏（如 AlGaN 中 Al 含量不均）
- 量子阱厚度涨落、应变不均匀
- 仪器分辨率（狭缝宽度、光栅）

**FWHM 判读**：GaN 近带边室温典型 30–60 nm；显著变宽（> 100 nm）通常意味着多峰叠加或强无序。**如果 FWHM 接近光谱窗口宽度，那不是宽峰，是拟合失败**——用 `R2` 图确认。

**三种 FWHM 算法怎么选**：

| 算法 | 优点 | 缺点 | 建议 |
| --- | --- | --- | --- |
| half-max | 快、不假设线型、无参数 | 对噪声和基线敏感 | **默认先用它** |
| Gaussian | 抗噪、给解析参数 | 每像素 0.4 ms，假设对称 | 需要精确数值时 |
| Lorentzian | 适合洛伦兹线型 | 同上，且尾部收敛慢 | 谱线明显带长尾时 |

#### 6.4 拟合质量类

| 指标 | 定义 | 范围 | 说明 |
| --- | --- | --- | --- |
| **R²** | `1 − SS_res / SS_tot` | 0–1 | 决定系数。1 表示完美拟合 |
| **BIC** | `n·ln(RSS/n) + k·ln(n)` | 越小越好 | 贝叶斯信息准则，用于**选峰数** |

**R² 怎么读**：

| R² | 含义 |
| --- | --- |
| > 0.95 | 单峰模型成立，FWHM 可信 |
| 0.8 – 0.95 | 略有偏差，可能有肩或弱多峰 |
| 0.4 – 0.8 | 单峰模型勉强，FWHM 谨慎使用 |
| < 0.4 | **拟合无效**，软件判为失败并显示 0 |

`SS_tot = Σ(I − Ī)²` 是数据相对自身均值的总变异，`SS_res = Σ(I − Î)²` 是残差平方和。注意 R² 对**平坦无峰**的光谱没有意义（`SS_tot ≈ 0` 时返回 NaN）。

**BIC 为什么能选峰数**：多加一个峰必然让 RSS 下降，所以不能只看 R²。BIC 用 `k·ln(n)` 惩罚参数个数 `k`（每个峰 3 个参数 + 1 个基线），只有残差下降足够多才值得多一个峰。这样单峰不会被拆成两个。

#### 6.5 趋势拟合参数

| 参数 | 符号 | 单位 | 物理含义 | 典型值 |
| --- | --- | --- | --- | --- |
| 零温带隙 | **E0** | eV | 外推到 T→0 K 的带隙能量 | GaN ≈ 3.47 |
| 温度系数 | **α** | eV/K | 带隙随温度的收缩速率 | 1e-4 ~ 1e-3 |
| 德拜相关常数 | **β** | K | Varshni 的曲率参数 | 200 – 1000 |
| 激活能 | **Ea** | eV | 非辐射复合的势垒高度 | 几十 meV ~ 几百 meV |
| 强度极限 | **I0** | counts | Arrhenius 中 T→∞ 的饱和强度 | 与峰强度同量级 |
| 预因子 | **C** | 无量纲 | Arrhenius 中猝灭的强弱 | 10² – 10³ |

**Varshni**：`E(T) = E0 − αT²/(T+β)`

- T→0 时 E→E0，T→∞ 时 E→E0−αT（线性收缩）
- β 越大，收缩越晚发生

**Arrhenius**：`I(T) = I0 / (1 + C·e^(−Ea/kT))`，其中 `k = 8.617×10⁻⁵ eV/K`

- 低温时 `e^(−Ea/kT) → 0`，I → I0（强度饱和）
- 高温时强度按 `I0/C·e^(Ea/kT)` 塌缩，斜率就是 Ea
- **Ea 的物理意义**：非辐射通道需要翻越的势垒。Ea 越小，该通道越容易开启，材料越不耐高温

**Ea 判读参考**：

| Ea | 常见解释 |
| --- | --- |
| 10 – 50 meV | 浅施主/受主、激子束缚 |
| 50 – 200 meV | 缺陷相关非辐射中心 |
| > 200 meV | 深能级、热发射出势阱 |

#### 6.6 采集与处理参数

| 参数 | 含义 | 单位 |
| --- | --- | --- |
| **Wavelength axis** | 每个光谱通道对应的波长，来自 OME-XML 的 `EmissionWavelength` | nm |
| **Channel / SizeC** | 光谱通道数，等于波长 bin 数，等于光谱页数 | 个 |
| **Spectrum** | 单个像素沿波长轴的强度序列 | counts vs nm |
| **Spectral cube** | 三维数据 `行 × 列 × 波长` | — |
| **Pixel size** | 空间采样步长，来自 OME `PhysicalSizeX/Y` | nm/px |
| **Smoothing** | 拟合前的 Hann 窗平滑点数 | 点 |
| **PCA components** | 保留的主成分个数 | 个 |
| **Explained variance** | 保留成分占总方差的比例 | % |

**Pixel size 和采集参数的关系**：文件名里的 `200um-75x75-22nm` 表示视场 200 µm、网格 75×75、步长 22 nm（≈ 200/75×8，实际以元数据为准）。线扫距离和出版图比例尺都由它换算。

**Smoothing 建议**：只在拟合前用来抑制噪声，不改变显示数据。5 点适合弱信号，9–15 点适合中等信噪比，25 点会明显压低窄峰——**不要用它美化结果**。

**PCA 注意事项**：解释方差高（> 95%）说明少数主成分就能重建数据，是数据冗余度高、信噪比好的表现。但 PCA 会**压低弱峰和孤立特征**，做定量比较前必须切回 Off。

**降采样参数**：

| 参数 | 含义 |
| --- | --- |
| `subsampled` | 是否发生降采样 |
| `wavelengthStride` | 波长方向每 N 帧取 1 |
| `spatialScale` | 空间方向抽取倍数 |
| `frameIndices` | 实际保留了哪些原始帧号 |

降采样后定量结果必须对**降采样后的网格**解释，不能直接和原始分辨率的数值逐点比较。

#### 6.7 导出相关

| 项目 | 说明 |
| --- | --- |
| **uint16 缩放** | 超过 65535 的值按比例缩放，缩放系数写入摘要警告 |
| **PhysicalSizeX/Y** | 保留各采集层真实像素尺寸，不按 ROI 范围重算 |
| **PositionX/Y** | TIFF 里存绝对值（有理数不能为负），OME 里存带符号米制值 |
| **SubFileType=1** | 标记第 0 页为缩略/预览页，符合 OME 规范 |

### 7. 光谱拟合（点击切换模式）

**在光谱图上点一次 = 开启，再点一次 = 关闭。**

开启后进入拟合并**自动跟随像素**：

| 操作 | 结果 |
| --- | --- |
| 点光谱图（第 1 次） | 开启，拟合当前谱 |
| 点主图换像素 | **自动拟合新像素的谱** |
| 再换一个像素 | 继续自动拟合 |
| 点光谱图（第 2 次） | 关闭，恢复原始谱线与标题，**不残留任何标注、虚线或图例** |
| 关闭后再换像素 | 不再拟合 |

主图光谱和 ROI 光谱各自独立开关。拟合时显示：原谱蓝色实线、拟合曲线深灰虚线、各分量彩色点线、每峰标注中心波长/FWHM/峰强度、中心位置垂直虚线、标题显示分量数与 R²。

峰数由 **BIC 准则**自动决定，单峰不会被拆成多个。实测：单峰合成谱正确识别为 1 峰；三峰合成谱精确恢复 450/25、520/40、610/70（R² = 1.00000）。某像素拟合失败时静默退回原始谱线，不弹窗打扰。

### 8. 趋势拟合面板（Trend / fit panel）

研究某个物理量随外部条件的变化规律。

**操作步骤**

```
① 主窗口框好一个 ROI
② 右侧 Analysis 选 'Trend / fit panel' → Open
③ 填 Excitation 值（温度实验填 K，电压实验填 V）
④ 点 [Add current ROI] 记录一个点
⑤ 换 ROI 或换文件，重复 ③④
⑥ 攒够 4 个以上点，选拟合类型 → [Fit]
```

**每个点记录什么**：激励值、峰 nm、FWHM nm、峰 eV（= 1239.84/λ）、峰值强度。峰位优先取单峰高斯拟合；失败则取多峰分解的主分量；再失败用原始峰值配半高宽。

**五种拟合**

| 选项 | 公式 | 横轴 | 纵轴 | 输出 |
| --- | --- | --- | --- | --- |
| Varshni | `E(T) = E0 − αT²/(T+β)` | 温度 K | 峰值能量 eV | E0、α、β、R² |
| Arrhenius | `I(T) = I0 / (1 + C·e^(−Ea/kT))` | 温度 K | **峰值强度** | I0、C、Ea、R² |
| Linear | `y = ax + b` | 任意 | 峰值能量 eV | a、b、R² |
| Quadratic | `y = ax² + bx + c` | 任意 | 峰值能量 eV | a、b、c、R² |
| Power law | `y = a·x^b` | 任意 | 峰值能量 eV | a、b、R² |

**参数怎么读**

- `E0`：外推到 0 K 的带隙能量，GaN 约 3.47 eV
- `α`：温度系数，量级通常 1e-4 ~ 1e-3 eV/K
- `β`：与德拜温度相关，通常 200–1000 K
- `Ea`：**激活能**，几十 meV 多为浅缺陷，几百 meV 涉及深能级
- `R²`：低于 0.9 基本说明模型不适用

**四个必须注意**

1. Varshni / Arrhenius 是**温度定律**，填电压算出的数没有物理含义——电压实验请用 Linear / Quadratic / Power
2. 温度必须填**开尔文**，摄氏会让 Ea 完全错
3. 至少 4 个点才能拟合 3 参数模型
4. 所有点的峰值提取应来自同一套判据，否则数值不可比

实测验证（已知参数合成数据）：Varshni 精确恢复 E0=3.4200、α=7.7e-4、β=600；Arrhenius 精确恢复 I0=1000、C=500、Ea=0.1500 eV，两者 R² 均为 1.00000。

### 9. 其它操作

**看单像素光谱**：直接在左上主图上点，右上显示该像素完整光谱。

**线扫**：右侧 `Analysis` 选 `Line scan` → `Open` → **在主图或 ROI 图上点两点**。ROI 图上的点击自动换算回原图坐标，越界自动钳到 ROI 内。输出沿线积分强度、峰值/质心漂移、光谱瀑布图，距离用采集像素尺寸换算为 nm。

**主图和 ROI 同时看不同映射**：两处按钮完全独立，可主图 `Peak WL` + ROI 图 `FWHM` 同时显示。

### 10. 结果可信度自检

看到好看的图先别信，两步核查：

1. **看 `R2` 映射**：暗处说明单峰模型不适用，那里 FWHM 不可信
2. **对照 `SEM Survey`**：右侧 Display Mode 切过去，确认 CL 亮区与样品结构对得上

软件已做的物理过滤：宽度 > 光谱窗口一半 → 无效；R² < 0.4 → 无效。

**所以 FWHM 图上的 0 不一定是没信号，也可能是拟合失败。**

### 11. 特殊数据

#### 角分辨（AR）

导入页名为 `Angle-resolved` 的文件时：

- 自动识别，状态栏标 `angle-resolved dataset`
- 这类文件 OME 元数据**没有波长标定**（`Instrument/Spectrograph/@wavelength` 为 `0.0`，也没有 `EmissionWavelength`），软件用**通道序号**（1…N）作轴并明确标注，绝不编造 400–800 nm
- 峰值图改名 **Peak Channel**，用非波长色图（可见光色图会假暗示已标定）
- 线扫距离用角度单位，出版图不画 µm 比例尺

要真实能量/波长必须**外部标定**（汞灯、氘灯已知谱线）。纯成像 CL 文件（如页名 `CL intensity` 无光谱维）会被明确拒绝，不会被硬套成光谱模型。

#### 大文件

分配前先检查立方体大小。超过工作预算时自动降采样：

- 预算 = `min(空闲物理内存 × 0.25, 1.5 GB)`，下限 0.25 GB
- 先按波长隔帧，仍超则再按空间整数抽取
- 降采样会弹警告，`data.subsampled`、`data.wavelengthStride`、`data.spatialScale`、`data.frameIndices` 记录实际保留了哪些帧

实测：

| 文件 | 页数 | 立方体 | 结果 |
| --- | --- | --- | --- |
| 6kV 75×75 | 1027 | 75×75×1024 | 完整，2 秒 |
| 4.2kV | 1027 | 100×100×1024 | 完整，2.5 秒 |
| CL 10kV hole255nm | 2565 | 4×4×2560 | 完整，7 秒 |
| spec-30kV | 2052 | 66×13×2048 | 完整，6 秒 |
| AR AlGaN side view | 1753 | 1080×1100×725 | 完整，73 秒 |
| AR AlGaN MQW 6kV | 2159 | 1080×1100×2156 | 4.77 GB，降采样到 1078 帧，158 秒 |
| AR AlGaN N layer | 2017 | 1080×1100×2014 | 4.46 GB，降采样到 1007 帧，140 秒 |

跑大文件前关掉其它占内存程序。

### 12. OME-TIFF 结构与回写

| 索引 | 页名 | 内容 |
| --- | --- | --- |
| 0 | `Composited image` | 8-bit RGB 预览，`SubFileType=1` |
| 1 | `Secondary electrons survey` | 16-bit SEM 巡视图 |
| 2 | `Secondary electrons concurrent` | 16-bit 并发图 |
| 3..N+2 | `Spectrum with Spectrometer` | 每波长 bin 一页 |

每个图像保留自己的分辨率。参考采集中预览与巡视图为 512×384 @ 13.63 nm/px，并发图与光谱页为 100×100 @ 20 nm/px，写出时保留这种差异而非统一压平。OME-XML **只写入第 0 页** `ImageDescription`，`TiffData` 的 `IFD` 索引从 0 连续排列，与 ODEMIS 一致。

**波长轴恢复顺序**：主来源是每个光谱 `Channel` 一个 `EmissionWavelength` 并升序排列（保留非均匀 bin 间距）。仅当通道数与光谱页数不符时才依次回退：`Spectrograph/@wavelength` → 正则兜底 → TIFF `UnknownTags` 含 `wave` → XML 中的起止 nm 字面量 → 最后用正确长度的默认 400–800 nm 轴并警告。

### 13. 常见坑

1. ROI 和线扫都在**左上主图**（或 ROI 图）上点，不是点光谱图
2. 点映射按钮前必须先框 ROI，否则提示 No ROI Selected
3. 改波长滑块只有 `Intensity` / `Ratio` 会重算，其它映射不依赖波段
4. PCA 去噪改变定量值，比较前确认档位
5. AR 的通道号不是波长，别当 nm 用
6. FWHM 图上的 0 可能是拟合失败，用 `R2` 图区分
7. Varshni / Arrhenius 只对温度有意义
8. 大文件读得慢是正常的

### 14. 出错信息对照

| 报错 | 含义 | 怎么办 |
| --- | --- | --- |
| `odemis:noSpectralData` | 没有光谱页，是纯成像数据 | 换文件 |
| `odemis:notSpectralStack` | 页名既无 Spectrum 也无 Angle-resolved | 换文件 |
| `odemis:noWavelengthAxis` | 有光谱页但波长元数据对不上 | 软件拒绝编造，检查文件 |
| Mapping Failed | ROI 框到图像外 | 重框 |
| No ROI Selected | 没框 ROI 就点了映射/分析 | 先 Select ROI |
| Could not fit this spectrum | 点数太少或无清晰峰 | 换像素 |
| Fit failed（趋势面板） | 不足 4 点，或 T 含 0 | 补点 / 用开尔文 |

### 15. 已知限制

- 逐像素拟合约 0.35 ms/像素，100×100 的 `fwhm_gauss` 映射约需 35 秒；先用 half-max 快速看
- TIFF 的 `XPosition`/`YPosition` 是有理数不能为负，而 OME `Plane/@PositionX` 是有符号米制坐标；写出时 TIFF 里存绝对值、OME 里存带符号值
- 写 OME-XML 只在第 0 页：每页都写会把 11.6 MB 膨胀到约 551 MB，而 OME 读取器只看第一个 IFD
- 导出 ROI 时 `PhysicalSizeX/Y` 保留各采集层的真实像素尺寸，不按 ROI 范围重算
- 超过 `uint16` 范围的值导出时缩放并在摘要警告中报告
- AR 数据导出仍是简化格式（单个 `Image`，而非 ODEMIS 的 N 个独立 `Image`）

### 16. 项目结构

```
odemis-tiff-analyser-matlab/
|-- Odemis_Tiff_Analyser.m        入口，构建界面
|-- +odemis/                     136 个 .m 文件（135 个包函数 + 入口）
|   |-- 读取解析    readOdemisTiff / locateSpectralPages / parseChannelWavelengths
|   |-- 映射计算    computeMappingCube / updateBandMappingFast / buildMappingOptions
|   |-- 光谱拟合    nonlinearSpectrumFit / fitMultiPeakSpectrum / annotateSpectrumFit
|   |-- 界面渲染    renderTotalMap / renderRoiMap / drawMainOverlays
|   |-- 导出回写    writeOdemisTiff / buildOmeXml / exportAnalysisReport
|   |-- 趋势拟合    fitVarshni / fitArrhenius / fitTrend
|-- LICENSE
|-- README.md                    本文件（中英双语）
```

### 17. 无界面调用

```matlab
data = odemis.readOdemisTiff("scan.ome.tiff");
data.wavelengths          % 每通道波长轴，与文件存储一致
data.spectralCube         % 行 x 列 x 波长，uint16
data.surveyMap            % 真实 SEM 巡视图页（可能为空）

[map, info] = odemis.computeMappingCube(data, "fwhm_gauss", struct());
profile     = odemis.lineScanProfile(data, [50 10], [50 90], struct());
stats       = odemis.roiAverageSpectrum(data, [40 60], [40 60], struct());

appData.simulationData = data;
result  = odemis.buildRoiResult(appData, 30, 44, 25, 42, [400 600]);
summary = odemis.writeOdemisTiff("roi.ome.tiff", result);
```

### 18. ODEMIS 功能覆盖

| ODEMIS 能力 | 本工具 |
| --- | --- |
| 读取 CL 光谱 OME-TIFF 与逐通道波长轴 | 支持 |
| 带通积分强度投影 | 支持 |
| 图上取点光谱 | 支持 |
| 线光谱 / 线扫 | 支持 |
| ROI 平均光谱 | 支持 |
| 峰值波长、峰值强度图 | 支持 |
| FWHM 图（half-max / 高斯 / 洛伦兹） | 支持 |
| 光谱质心图 | 支持 |
| 峰值检测 | 支持 |
| 导出可被 ODEMIS 重开的 OME-TIFF | 支持，已用 Odemis Viewer 3.4.1 验证 |
| 仪器控制、实时采集、样品台移动 | 不适用（离线分析） |
| 时间序列模式 | 不适用 |

### 19. 许可

MIT，见 [LICENSE](LICENSE)。

作者：Sentong Wang，厦门大学。

---
---

<a id="english"></a>
## English

### 1. What this is

ODEMIS writes a CL acquisition as a multi-page OME-TIFF: an 8-bit composited preview, a secondary-electron survey image, a concurrent image, and then one page per spectrometer wavelength bin. The wavelength axis is **not** a regular TIFF tag. It lives in the OME-XML inside the `ImageDescription` of page 0, as one `EmissionWavelength` per `Channel` of the spectral `Image`.

This app does four things:

1. Parses that structure and recovers the wavelength axis, including non-uniform bin spacing
2. Per-pixel mapping analysis (7 mappings plus 3 FWHM algorithms)
3. Multi-peak spectral fitting, denoising, and temperature/voltage dependence fitting
4. Exports images, data, reports, and an OME-TIFF that ODEMIS can reopen

A MATLAB App for reading, exploring, analysing and re-exporting **ODEMIS / Delmic SPARC** cathodoluminescence (CL) spectral TIFF files. The round trip is verified with **Odemis Viewer 3.4.1**: the four-image OME-XML, IFD mapping, per-page resolution, physical pixel size, instrument block and `ExtraSettings` are reproduced page for page from the source acquisition.

### 2. Requirements

- MATLAB **R2020b or newer** (developed and verified on **R2025b**)
- Image Processing Toolbox (`imfinfo`, `imread`, `imresize`, `im2uint8`)
- Statistics and Machine Learning Toolbox (`prctile`)

The OME-XML reader is self-contained and does **not** need the Bioinformatics Toolbox. Savitzky-Golay and PCA denoising are implemented directly, so the Signal Processing Toolbox is not required either.

### 3. Quick start

```matlab
addpath('path/to/odemis-tiff-analyser-matlab')
Odemis_Tiff_Analyser
```

Shortest path through the UI:

```
1. [ImportTIFF] under the main map      pick a file
2. Drag Min / Max WL on the right       set the integration band
3. Click [Intensity] or another button  switch the mapping
4. [Select ROI], then two clicks        define the ROI
5. [FWHM v] under the ROI map           see the width map
6. Click the ROI spectrum               enter fit mode, follows the pixel
```

### 4. Layout

```
+----------------------+----------------------+------------------+
| (1) main map         | (2) point spectrum   | (5) controls     |
|   click = pick pixel |  click = toggle fit  |                  |
| [7 map buttons]      |                      |  Display Mode v  |
| [FWHM v]             | [Export v]           |  Smoothing v     |
+----------------------+----------------------+------------------+
| (3) ROI map          | (4) ROI spectrum     |  Denoise v       |
|   click = pick/scan  |  click = toggle fit  |  Min/Max WL ===  |
| [7 map buttons]      |                      |  [Select ROI]    |
| [FWHM v]             | [Export v]           |  Analysis v Open |
+----------------------+----------------------+------------------+
(6) status bar: current state, warnings, uncalibrated-axis notice
```

### 5. Controls

#### 5.1 The seven mapping buttons

Both the main map and the ROI map carry an identical set, and all four states (two mappings, two colormaps) are independent.

| Button | What it computes | Typical use |
| --- | --- | --- |
| `Intensity` | Spectral integral inside the slider band | Conventional CL intensity map |
| `Peak WL` | Wavelength of the maximum | Spectral shift across the sample |
| `Peak Int` | Maximum count over the full spectrum | Brightness, independent of the band |
| `Centroid` | Weighted mean wavelength `sum(l*I)/sum(I)` | More stable than Peak WL on broad or skewed peaks |
| `Ratio` | Ratio of two band integrals | Composition or strain gradients |
| `Integ` | Integral over the **whole** spectrum | Unlike Intensity, ignores the slider |
| `R2` | Single-Gaussian goodness of fit, 0-1 | **Tells you whether the other maps are trustworthy** |

Two pairs that are easy to confuse:

- `Intensity` vs `Integ`: the first integrates the slider band, the second always integrates every wavelength.
- `Peak WL` vs `Centroid`: the first takes the single highest point and jumps with noise; the second uses the centre of gravity of the whole spectrum. On a two-peak spectrum at 380 and 505 nm with a 1:2 ratio, Peak WL reports 505 nm while Centroid reports about 463 nm.

`Ratio` splits the slider band in half by default: with 400-600 it computes `sum(400-500) / sum(500-600)`. A value above 1 means the blue side wins, below 1 the red side.

#### 5.2 The `FWHM v` dropdown

| Algorithm | Method | Speed | When |
| --- | --- | --- | --- |
| FWHM half-max | Half-maximum crossings | Instant | **Default**, assumes no line shape |
| FWHM Gaussian | Per-pixel Gaussian fit | ~0.4 ms/px | When a strict width is needed |
| FWHM Lorentzian | Per-pixel Lorentzian fit | ~0.4 ms/px | For Lorentzian lines |

All three reject physically impossible fits: a width above half the spectral window, or R2 below 0.4, is marked invalid and drawn as zero.

Measured on the 6 kV dataset (431 nm window):

| Mapping | Worst FWHM before | After |
| --- | --- | --- |
| FWHM Gaussian | 300.6 nm | 60.9 nm |
| FWHM Lorentzian | 418.1 nm | 57.6 nm |

#### 5.3 The `Color v` dropdown

| Option | Purpose |
| --- | --- |
| Visible (380-780) | **Only meaningful with `Peak WL`.** Physically based wavelength-to-RGB |
| Parula / Turbo / Jet / HSV / Gray / Hot / Bone | Any mapping |

Pixels outside 380-780 nm are not silently flattened: the colormap gains a **UV end band** (black to magenta, 16 levels) below 380 nm and an **IR end band** (dark red to brown, 16 levels) above 780 nm. Colour still ramps with wavelength inside each end band, so 296 nm and 379 nm render differently. The title and status bar report the count and the actual out-of-range span.

#### 5.4 The `Export v` dropdown

| Main / ROI map | Spectrum |
| --- | --- |
| `-- Export --` (placeholder) | `-- Export --` (placeholder) |
| `Image or data...` to PNG/JPG/FIG/MAT/XLSX/PDF/EPS/SVG | `Image...` saves the plot |
| `ODEMIS OME-TIFF...` writes the **full four-image OME-TIFF that ODEMIS can open** | `Excel...` writes the curves |
| `Cropped TIFF...` writes only the ROI cube, lightweight | |

The export dropdown resets to `-- Export --` after each action, so **the same format can be selected repeatedly**.

The `image...` entry exports **the axes content itself** (PNG / TIFF / JPEG / PDF vector / EMF vector) at 300 dpi, without any buttons or dropdowns.

**The two TIFF exports**:

| | `ODEMIS OME-TIFF` | `cropped TIFF` |
| --- | --- | --- |
| Pages | 4 images, 1027 pages (preview + survey + concurrent + spectrum) | Spectral pages only |
| ODEMIS compatible | **yes**, verified with Odemis Viewer 3.4.1 | no |
| Keeps SEM layers | yes | no |
| Size (6kV 75x75) | 8.07 MB full frame / 2.34 MB ROI | ROI only, 2.42 MB |
| Use | hand to ODEMIS or archive | pull the ROI data quickly |

`ODEMIS OME-TIFF` exports the ROI when one exists and the full frame otherwise, always with the complete four-image structure and the EmissionWavelength axis. `cropped TIFF` writes only the spectral pages inside the ROI with a minimal OME-XML, which this app can re-import (verified with zero pixel deviation).

#### 5.5 Two views, two pixel grids

The main map can show two kinds of content whose **pixel grids differ**, and the app gates operations accordingly:

| Content | Grid | Pixel picking | ROI overlay |
| --- | --- | --- | --- |
| Any mapping (7 buttons) | Spectral grid (e.g. 75x75) | yes | yes |
| Display = CL Band Intensity | Spectral grid | yes | yes |
| Display = SEM Survey / Concurrent / Preview | SEM pixels (e.g. 512x384) | no | no |

When a SEM layer is shown the status bar says `different pixel grid; pixel picking and ROI overlay disabled`: clicking does not change the spectrum, the ROI box is hidden, and the colour limits are reset to that layer's own range. Choosing `Select ROI` or `Line Scan` while a SEM layer is visible switches the main map back to the mapping view first.

**Importing a new file clears any existing ROI**: acquisitions can use different spatial grids (75x75 versus 100x100 or 512x384), so keeping stale coordinates would be meaningless. The import dialog says so. In addition every ROI is clamped to the image extent, so a ROI left partly outside the frame is displayed using its valid portion instead of raising an error.

The mapping view and the raw-layer view each remember the other's settings, so switching back and forth does not lose the mapping type or the colormap.

#### 5.6 The right-hand panel

| Control | Purpose |
| --- | --- |
| `Display Mode v` | Which layer the main map shows: CL band, SEM survey, concurrent, RGB preview |
| `Smoothing v` | Hann-window smoothing (None / 5 / 9 / 15 / 25 points). Applies to the **displayed spectrum** and to the **FWHM / R2 fits**, not to Intensity, Peak WL or Centroid |
| `Denoise v` | Denoise the **working copy** (SG 11/21, PCA 4/8/16); the imported data is untouched |
| `Min / Max WL` | Integration band. **Updates the main map and the ROI map live while dragging**, no progress dialog, measured at 13-17 fps |
| `Select ROI` | Arm ROI selection, then click two opposite corners on the main map |
| `Analysis v` + `Open` | Line scan / ROI average spectrum / Trend and dependence fit |
| `Export v` + `Export` | Analysis report xlsx / spectral cube mat-h5 / publication figure |

**Where Smoothing applies**: only to the two spectrum plots and to the per-pixel FWHM and R2 fits. It does **not** change `Intensity`, `Peak WL`, `Peak Int`, `Centroid` or `Integ`, so seeing no difference on those maps is expected. Switch to `FWHM` to see the effect.

**Where Denoise applies**: to the whole working copy, so spectra, every mapping and every fit afterwards use the denoised data; the imported data stays in `simulationData` and switching to Off restores it. On completion the status bar reports the size of the change, for example:

> Denoise SG 11 pt: mean change 3.19 counts, max 1270, 87.9% of samples altered

**Comparing before and after**: while smoothing or denoising is active the spectrum plot also draws the untouched curve as a grey dotted line labelled `Raw (before processing)`, with the processed curve labelled `Processed`, and the title gains `| smoothed N pt` or `| denoised`.

Only **band-dependent** mappings are recomputed when the band changes (`Intensity`, `Ratio`, and the CL band layer in raw view). `Peak WL`, `FWHM`, `Centroid`, `Integ` and `R2` are not recomputed at all, which keeps dragging smooth. Above 30000 pixels the live path is skipped and the update happens on release.

### 6. What every number means

Each figure shown in the UI, what it computes, its unit, what it means physically, and how to judge it.

#### 6.1 Intensity quantities

| Quantity | Definition | Unit | Notes |
| --- | --- | --- | --- |
| **Intensity** | `sum I(l)` over the slider band | counts | Total emission inside the band, follows the slider |
| **Peak Int** | `max I(l)` over the full spectrum | counts | Single highest value, unaffected by the slider |
| **Integ** | `sum I(l)` over the **full** spectrum | counts | Same as Intensity but always full range |
| **Ratio** | `sum I(l in A) / sum I(l in B)` | dimensionless | Two-band ratio, A/B split at the slider midpoint |

**What a count is**: photon counts accumulated by the detector (PMT or CCD) during the integration time. It is a **relative** quantity with no absolute physical unit. Comparisons within one acquisition are valid; comparisons across acquisitions need normalisation (by beam current, integration time, or total spectrum).

**Why Ratio is more trustworthy than Intensity**: Intensity is affected by emission efficiency, sample thickness, surface topography and uneven illumination all at once. Ratio divides two bands inside the same pixel, so most of those common-mode factors cancel and what remains reflects a **genuine** composition or strain change.

#### 6.2 Wavelength quantities

| Quantity | Definition | Unit | Notes |
| --- | --- | --- | --- |
| **Peak WL** | `argmax_l I(l)` | nm | Position of the maximum, sensitive to noise |
| **Centroid** | `sum(l*I(l)) / sum I(l)` | nm | Centre of gravity of the whole spectrum |
| **Peak Channel** | `argmax_n I(n)` | channel index | AR data only, because there is no wavelength calibration |

**Converting peak wavelength to energy**: `E(eV) = 1239.84 / l(nm)`. For example 380.6 nm is 3.257 eV.

**How far apart Peak WL and Centroid can be**: for a symmetric single peak they nearly coincide (under 1 nm). A large difference means the peak is asymmetric or has multiple components, and that difference is itself useful information.

#### 6.3 Peak-shape quantities

| Quantity | Definition | Unit | Notes |
| --- | --- | --- | --- |
| **FWHM** | Full width at half maximum | nm | Narrow means a concentrated energy distribution |
| **Amplitude** | Fitted peak height above baseline | counts | |
| **Area** | Integrated peak area | counts*nm | `approx amplitude x FWHM x 1.0645` for a Gaussian |
| **Baseline** | Constant offset under the peak | counts | Edge-percentile estimate |

**What FWHM means physically**: it measures the energy broadening of the emission, which comes from

- intrinsic linewidth (very narrow when cold, phonon-broadened at room temperature),
- alloy composition fluctuation (non-uniform Al fraction in AlGaN, for example),
- well-width or strain inhomogeneity,
- instrument resolution (slit width, grating).

**Reading FWHM**: room-temperature GaN near-band-edge is typically 30-60 nm. Marked broadening above 100 nm usually means overlapping peaks or strong disorder. **If FWHM approaches the width of the spectral window, that is a failed fit, not a broad peak** - confirm with the `R2` map.

**Choosing an FWHM algorithm**: start with half-max because it is instant and assumes no line shape. Switch to Gaussian or Lorentzian when a strict numerical width is needed, accepting roughly 0.4 ms per pixel.

#### 6.4 Fit-quality quantities

| Quantity | Definition | Range | Notes |
| --- | --- | --- | --- |
| **R2** | `1 - SS_res / SS_tot` | 0-1 | Coefficient of determination |
| **BIC** | `n*ln(RSS/n) + k*ln(n)` | lower is better | Used to choose the number of peaks |

**Reading R2**:

| R2 | Meaning |
| --- | --- |
| above 0.95 | Single-peak model holds, FWHM is trustworthy |
| 0.8 to 0.95 | Slight deviation, possibly a shoulder or weak extra peak |
| 0.4 to 0.8 | Single-peak model is marginal, use FWHM with care |
| below 0.4 | **Invalid fit**, the app reports it as failed and draws zero |

Here `SS_tot = sum((I - mean(I))^2)` is the total variation and `SS_res = sum((I - I_fit)^2)` the residual. Note that R2 is meaningless for a flat spectrum with no peak: when `SS_tot` is near zero the value is NaN.

**Why BIC picks the peak count**: adding a peak always lowers the residual, so R2 alone would keep splitting. BIC charges `k*ln(n)` for the number of parameters `k` (three per peak plus one baseline), so an extra peak is only accepted when the residual drops enough to pay for it. That is what stops a single peak from being reported as two.

#### 6.5 Trend-fit parameters

| Parameter | Symbol | Unit | Meaning | Typical |
| --- | --- | --- | --- | --- |
| Zero-temperature gap | **E0** | eV | Gap extrapolated to T to 0 K | GaN approx 3.47 |
| Temperature coefficient | **alpha** | eV/K | Rate of gap shrinkage with temperature | 1e-4 to 1e-3 |
| Debye-related constant | **beta** | K | Curvature parameter of Varshni | 200 to 1000 |
| Activation energy | **Ea** | eV | Barrier height of the non-radiative path | tens to hundreds of meV |
| Saturation intensity | **I0** | counts | Arrhenius high-temperature limit | same order as peak intensity |
| Pre-factor | **C** | dimensionless | Strength of quenching | 100 to 1000 |

**Varshni**: `E(T) = E0 - alpha*T^2/(T+beta)`. As T goes to zero E approaches E0; at high T the shrinkage becomes linear with slope alpha. A larger beta delays the shrinkage.

**Arrhenius**: `I(T) = I0 / (1 + C*exp(-Ea/kT))` with `k = 8.617e-5 eV/K`. At low temperature the exponential vanishes and the intensity saturates at I0; at high temperature it collapses as `I0/C * exp(Ea/kT)`, whose slope is Ea.

**What Ea means**: the barrier the non-radiative channel must overcome. A small Ea means that channel opens easily and the material tolerates heat poorly.

| Ea | Common interpretation |
| --- | --- |
| 10 to 50 meV | Shallow donor or acceptor, exciton binding |
| 50 to 200 meV | Defect-related non-radiative centre |
| above 200 meV | Deep level, thermal emission out of a well |

#### 6.6 Acquisition and processing parameters

| Parameter | Meaning | Unit |
| --- | --- | --- |
| **Wavelength axis** | Wavelength per spectral channel, from `EmissionWavelength` in the OME-XML | nm |
| **Channel / SizeC** | Number of spectral channels, equal to wavelength bins and to spectral pages | count |
| **Spectrum** | Intensity along the wavelength axis for one pixel | counts vs nm |
| **Spectral cube** | Three-dimensional data, rows x columns x wavelengths | - |
| **Pixel size** | Spatial sampling step from OME `PhysicalSizeX/Y` | nm/px |
| **Smoothing** | Hann-window width applied before fitting | points |
| **PCA components** | Number of retained principal components | count |
| **Explained variance** | Fraction of total variance captured | % |

**Pixel size and acquisition settings**: a filename such as `200um-75x75-22nm` means a 200 um field of view on a 75x75 grid with a 22 nm step. Line-scan distance and the publication scale bar are both derived from it.

**Smoothing guidance**: it only suppresses noise before fitting and never changes the displayed data. Five points suits weak signal, 9-15 suits moderate signal-to-noise, and 25 visibly suppresses narrow peaks - do not use it to make results look better.

**PCA caveat**: a high explained variance (above 95%) means a few components reconstruct the data well, which indicates redundancy and good signal-to-noise. However PCA **suppresses weak and isolated features**, so switch it back to Off before any quantitative comparison.

**Subsampling fields**:

| Field | Meaning |
| --- | --- |
| `subsampled` | Whether subsampling occurred |
| `wavelengthStride` | Take every Nth frame along wavelength |
| `spatialScale` | Spatial decimation factor |
| `frameIndices` | Which original frame numbers were kept |

After subsampling, quantitative results must be interpreted against the reduced grid and cannot be compared point by point with full-resolution values.

#### 6.7 Export-related

| Item | Meaning |
| --- | --- |
| **uint16 scaling** | Values above 65535 are scaled down and the factor is reported in the summary warnings |
| **PhysicalSizeX/Y** | Keeps each acquisition layer's real pixel size instead of recomputing from the ROI extent |
| **PositionX/Y** | Stored as an absolute value in the TIFF tag (rationals cannot be negative) and as a signed metre value in the OME-XML |
| **SubFileType=1** | Marks page 0 as a reduced-resolution page, as the OME spec expects |

### 7. Spectrum fitting (click to toggle)

**Click a spectrum once to start, click again to stop.**

Once enabled it **follows the pixel automatically**:

| Action | Result |
| --- | --- |
| First click on a spectrum | Mode on, fits the current spectrum |
| Click a new pixel on the main map | **Refits to the new spectrum** |
| Click yet another pixel | Keeps refitting |
| Second click on the spectrum | Mode off, restores the raw curve and title |
| Change pixel after switching off | No fitting |

The point spectrum and the ROI spectrum toggle independently. While fitting, the measured curve stays solid blue, the model is overlaid as a darker dashed line, each component is dotted, every peak is annotated with centre wavelength, FWHM and peak intensity, and the title reports the component count and R2.

The peak count is chosen by **BIC**, so a single peak is not split in two. Verified: a one-peak synthetic spectrum yields one component; a three-peak synthetic spectrum recovers 450/25, 520/40 and 610/70 exactly at R2 = 1.00000. When a pixel cannot be fitted the raw curve is restored silently instead of raising a dialog on every click.

### 8. Trend / fit panel

Studies how a physical quantity varies with an external condition.

```
1. Define an ROI on the main window
2. Analysis -> Trend / fit panel -> Open
3. Enter the excitation value (temperature in K, or voltage in V)
4. [Add current ROI] records one point
5. Change the ROI or the file and repeat 3-4
6. With at least 4 points, choose a model and press [Fit]
```

**What a recorded point holds**: excitation value, peak wavelength, FWHM, peak energy (`1239.84 / lambda`) and peak intensity. The peak position comes from the single-Gaussian fit first, then from the dominant component of the multi-peak decomposition, and finally from the raw maximum with the half-maximum width.

| Model | Equation | X axis | Y axis | Output |
| --- | --- | --- | --- | --- |
| Varshni | `E(T) = E0 - alpha*T^2/(T+beta)` | temperature K | peak energy eV | E0, alpha, beta, R2 |
| Arrhenius | `I(T) = I0 / (1 + C*exp(-Ea/kT))` | temperature K | **peak intensity** | I0, C, Ea, R2 |
| Linear | `y = ax + b` | any | peak energy eV | a, b, R2 |
| Quadratic | `y = ax^2 + bx + c` | any | peak energy eV | a, b, c, R2 |
| Power law | `y = a*x^b` | any | peak energy eV | a, b, R2 |

**Four things to watch**

1. Varshni and Arrhenius are **temperature laws**. Feeding an acceleration voltage produces a number with no physical meaning; use Linear, Quadratic or Power law for voltage series.
2. Temperature must be in **kelvin**. Celsius puts the exponent in Arrhenius completely wrong.
3. Three-parameter models need at least four points.
4. Every point should use the same peak-extraction criterion, otherwise the values are not comparable.

Verified against synthetic data with known parameters: Varshni recovers E0 = 3.4200, alpha = 7.7e-4 and beta = 600; Arrhenius recovers I0 = 1000, C = 500 and Ea = 0.1500 eV, both at R2 = 1.00000.

### 9. Other operations

**Point spectrum**: click anywhere on the top-left main map and the full spectrum of that pixel appears top right.

**Line scan**: Analysis -> Line scan -> Open, then **click two points on either the main map or the ROI map**. Clicks on the ROI map are converted back to full-image coordinates and clamped to the ROI. The result window shows the intensity profile along the line, peak-wavelength and centroid traces, and a spectral waterfall, with distance in nm from the acquisition pixel size.

**Different mappings side by side**: the two panels are fully independent, so the main map can show `Peak WL` while the ROI map shows `FWHM` at the same time.

### 10. Sanity-checking a result

1. **Look at the `R2` map**: dark regions mean the single-peak model does not apply, so FWHM there is not trustworthy.
2. **Overlay `SEM Survey`**: switch Display Mode and confirm that the CL bright regions line up with the sample structure.

The app already rejects fits whose width exceeds half the spectral window or whose R2 is below 0.4.

**A zero on an FWHM map therefore does not necessarily mean no signal; it can also mean a failed fit.**

### 11. Special data

**Angle-resolved (AR)**. Files whose pages are named `Angle-resolved` are recognised automatically and the status bar says `angle-resolved dataset`. Such files carry **no wavelength calibration** (`Instrument/Spectrograph/@wavelength` is `0.0` and there are no `EmissionWavelength` entries), so the app uses the **spectral channel index** (1..N) as the axis and labels it explicitly rather than inventing a 400-800 nm range. Peak maps are renamed **Peak Channel** and use a non-wavelength colormap, line-scan distance is reported in angle units, and publication figures omit the micrometre scale bar. Real energy or wavelength values must be calibrated externally. Imaging-only CL files are rejected with a clear error instead of being forced into a spectral model.

**Large datasets**. Cube size is checked before allocation. The working budget is `min(free physical memory x 0.25, 1.5 GB)` with a 0.25 GB floor. Above it the reader first decimates the spectral axis, then the spatial axes if still too large, and records `data.subsampled`, `data.wavelengthStride`, `data.spatialScale` and `data.frameIndices`.

| File | Pages | Cube | Result |
| --- | --- | --- | --- |
| 6kV 75x75 | 1027 | 75x75x1024 | full, 2 s |
| 4.2kV | 1027 | 100x100x1024 | full, 2.5 s |
| CL 10kV hole255nm | 2565 | 4x4x2560 | full, 7 s |
| spec-30kV | 2052 | 66x13x2048 | full, 6 s |
| AR AlGaN side view | 1753 | 1080x1100x725 | full, 73 s |
| AR AlGaN MQW 6kV | 2159 | 1080x1100x2156 | 4.77 GB, subsampled to 1078 frames, 158 s |
| AR AlGaN N layer | 2017 | 1080x1100x2014 | 4.46 GB, subsampled to 1007 frames, 140 s |

Close other memory-hungry programs before opening a very large file.

### 12. OME-TIFF layout and write-back

| Index | Page name | Content |
| --- | --- | --- |
| 0 | `Composited image` | 8-bit RGB preview, `SubFileType=1` |
| 1 | `Secondary electrons survey` | 16-bit SEM survey map |
| 2 | `Secondary electrons concurrent` | 16-bit concurrent map |
| 3..N+2 | `Spectrum with Spectrometer` | One page per wavelength bin |

Each image keeps its own resolution. In the reference acquisition the preview and survey pages are 512x384 at 13.63 nm/px while the concurrent and spectral pages are 100x100 at 20 nm/px; the writer preserves that difference instead of flattening everything onto one grid. The OME-XML is written **only into page 0** `ImageDescription`, with `TiffData` `IFD` indices contiguous from zero, exactly as ODEMIS does.

**Wavelength axis recovery order**: the primary source is one `EmissionWavelength` per spectral `Channel`, sorted ascending, which preserves non-uniform bin spacing. Only when the channel count does not match the number of spectral pages does the reader fall back, in order, to `Instrument/Spectrograph/@wavelength`, regex scans of the raw description, TIFF `UnknownTags` containing `wave`, a start-end nm literal, and finally a default 400-800 nm axis of the correct length with a warning.

### 13. Common pitfalls

1. ROI selection and line scan both start from the **main map** (or the ROI map), never from a spectrum plot.
2. A mapping button needs an existing ROI, otherwise it reports No ROI Selected.
3. Changing the band only recomputes `Intensity` and `Ratio`; the other mappings do not depend on it.
4. PCA denoising changes quantitative values, so confirm the setting before comparing.
5. The AR channel index is not a wavelength; do not treat it as nm.
6. A zero on an FWHM map may be a failed fit; use the `R2` map to tell the difference.
7. Varshni and Arrhenius are only meaningful for temperature series.
8. Large files are slow to read; this is expected.

### 14. Error messages

| Message | Meaning | Action |
| --- | --- | --- |
| `odemis:noSpectralData` | No spectral pages, imaging-only data | Use a different file |
| `odemis:notSpectralStack` | No page is named Spectrum or Angle-resolved | Use a different file |
| `odemis:noWavelengthAxis` | Spectral pages exist but the wavelength metadata does not match | The app refuses to invent an axis; inspect the file |
| Mapping Failed | The ROI lies outside the image | Reselect |
| No ROI Selected | A mapping or analysis was requested without an ROI | Select an ROI first |
| Could not fit this spectrum | Too few points or no clear peak | Try another pixel |
| Fit failed (trend panel) | Fewer than 4 points, or T contains zero | Add points, use kelvin |

### 15. Known limitations

- Per-pixel fitting costs about 0.35 ms per pixel, so a `fwhm_gauss` map over 100x100 takes roughly 35 s. Use half-max for a quick look first.
- TIFF `XPosition`/`YPosition` are rationals and cannot be negative, while OME `Plane/@PositionX` is a signed metre coordinate; the writer stores the absolute value in the TIFF tag and the signed value in the OME-XML.
- OME-XML is emitted only on page 0. Repeating it on every page inflates an 11.6 MB file to roughly 551 MB, and OME readers only consult the first IFD.
- When exporting an ROI, `PhysicalSizeX/Y` keeps each layer's real pixel size rather than being recomputed from the ROI extent.
- Values above the `uint16` range are scaled on export and reported in the summary warnings.
- AR export remains a simplification: a single `Image` instead of ODEMIS's N separate ones.

### 16. Project layout

```
odemis-tiff-analyser-matlab/
|-- Odemis_Tiff_Analyser.m        entry point, builds the UI
|-- +odemis/                     136 .m files (one entry plus 135 package functions)
|   |-- reading      readOdemisTiff / locateSpectralPages / parseChannelWavelengths
|   |-- mappings     computeMappingCube / updateBandMappingFast / buildMappingOptions
|   |-- fitting      nonlinearSpectrumFit / fitMultiPeakSpectrum / annotateSpectrumFit
|   |-- rendering    renderTotalMap / renderRoiMap / drawMainOverlays
|   |-- exporting    writeOdemisTiff / buildOmeXml / exportAnalysisReport
|   |-- trends       fitVarshni / fitArrhenius / fitTrend
|-- LICENSE
|-- README.md                    this file, Chinese and English
```

### 17. Headless use

```matlab
data = odemis.readOdemisTiff("scan.ome.tiff");
data.wavelengths          % per-channel axis, exactly as stored
data.spectralCube         % rows x cols x wavelengths, uint16
data.surveyMap            % real SEM survey page (may be empty)

[map, info] = odemis.computeMappingCube(data, "fwhm_gauss", struct());
profile     = odemis.lineScanProfile(data, [50 10], [50 90], struct());
stats       = odemis.roiAverageSpectrum(data, [40 60], [40 60], struct());

appData.simulationData = data;
result  = odemis.buildRoiResult(appData, 30, 44, 25, 42, [400 600]);
summary = odemis.writeOdemisTiff("roi.ome.tiff", result);
```

### 18. ODEMIS feature coverage

| ODEMIS capability | This app |
| --- | --- |
| Read CL spectral OME-TIFF with a per-channel wavelength axis | yes |
| Band-pass intensity projection | yes |
| Point spectrum from the map | yes |
| Line spectrum / line scan | yes |
| ROI average spectrum | yes |
| Peak wavelength and peak intensity maps | yes |
| FWHM maps (half-max, Gaussian, Lorentzian) | yes |
| Spectral centroid map | yes |
| Peak detection | yes |
| Export an OME-TIFF ODEMIS can reopen | yes, verified with Odemis Viewer 3.4.1 |
| Instrument control, live acquisition, stage moves | not applicable (offline analysis) |
| Time-series modes | not applicable |

### 19. License

MIT, see [LICENSE](LICENSE).

Author: Sentong Wang, Xiamen University.
