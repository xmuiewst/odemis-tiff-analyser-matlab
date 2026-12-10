# 使用指南

ODEMIS CL 光谱 TIFF 分析工具。基于 MATLAB R2025b 实测编写。

---

## 1. 启动

```matlab
addpath('D:\文件\厦门大学\SSLAB课题组\仿真\3DCL\Simulation_GPU\odemis-tiff-analyser')
Odemis_Tiff_Analyser
```

新开 MATLAB 都要先 `addpath`，或用 `pathtool` 永久加入路径。

---

## 2. 界面速览

```
┌──────────────────────┬──────────────────────┬──────────────────┐
│ 左上  主图            │ 右上  像素光谱        │ Visualization    │
│       ↑点这里选像素    │ ↑点这里自动拟合       │ Options          │
│  Intensity PeakWL …  │                      │                  │
│  Ratio Integ R2 FWHM │  Export ▼            │  Display Mode ▼  │
│  Color▼ Import Export│                      │  Smoothing ▼     │
├──────────────────────┼──────────────────────┼──────────────────┤
│ 左下  ROI 图          │ 右下  ROI 光谱        │  Denoise ▼       │
│       ↑点这里选ROI像素 │ ↑点这里自动拟合       │                  │
│  Intensity PeakWL …  │                      │  Min WL ════     │
│  Ratio Integ R2 FWHM │  Export ▼            │  Max WL ════     │
│  Color▼ Export       │                      │  [Select ROI]    │
└──────────────────────┴──────────────────────┴──────────────────┘
                         状态栏（最底部）
```

四张图 + 右侧控制面板 + 底部状态栏。

---

## 3. 五分钟上手

```
① 点主图下方  [ImportTIFF]          选文件
② 拖右侧 Min WL / Max WL            定积分波段
③ 点主图下方  [Intensity] 等按钮     换映射
④ 点右侧      [Select ROI]          再在主图上点两个对角点
⑤ 点ROI图下方 [FWHM ▼] 选算法        看ROI的半高宽分布
⑥ 点右下光谱图                       自动多峰拟合+标注
```

---

## 4. 控件详解

### 4.1 主图 / ROI 图下方（两处结构相同，各自独立）

```
第1行  [Intensity] [Peak WL] [Peak Int] [Centroid]
第2行  [Ratio]     [Integ]   [R2]       [FWHM ▼]
第3行  [Color ▼]   [ImportTIFF / —]     [Export ▼]
```

**7 个映射按钮 + FWHM 下拉：**

| 按钮 | 算什么 | 什么时候用 |
| --- | --- | --- |
| Intensity | 滑块波段内的光谱积分 | 常规 CL 强度分布 |
| Peak WL | 每个像素峰值所在波长 | 看发光峰位漂移 |
| Peak Int | 每个像素最大计数 | 看发光强度（不受波段影响） |
| Centroid | 光谱加权平均波长 | 峰形宽时比 Peak WL 稳 |
| Ratio | 两个波段的强度比 | 看成分/应变梯度 |
| Integ | 全波段积分 | 与 Intensity 不同，固定全谱 |
| R2 | 单峰高斯拟合优度 | **判断其它映射可不可信** |
| FWHM ▼ | 半高宽，三选算法 | 见下表 |

**FWHM 三种算法：**

| 算法 | 速度 | 适用 |
| --- | --- | --- |
| FWHM half-max | 瞬时 | 首选，直接量半高宽 |
| FWHM Gaussian | 约 0.4 ms/像素 | 需要严格宽度时 |
| FWHM Lorentzian | 约 0.4 ms/像素 | 谱线洛伦兹线型时 |

**Color ▼ 颜色轴（与映射类型解耦）：**

| 选项 | 说明 |
| --- | --- |
| Visible (380-780) | 仅 Peak WL 有意义，物理真彩；超范围用 UV/IR 端色带标注 |
| Parula / Turbo / Jet / HSV / Gray / Hot / Bone | 任意映射通用 |

**Export ▼ 导出：**

| 选项 | 产物 |
| --- | --- |
| Export: image/data... | PNG / JPG / FIG / MAT / XLSX / PDF / EPS / SVG 任选 |
| Export: OME-TIFF | ROI 存成 ODEMIS 可直接打开的多页 TIFF |

### 4.2 光谱图下方

```
[Export ▼]    image（PNG/TIFF/PDF/EPS/SVG）  或  Excel（曲线数据）
```

### 4.3 右侧控制面板

| 控件 | 作用 |
| --- | --- |
| Display Mode ▼ | 主图显示哪个图层：CL 波段积分 / SEM 巡视图 / 并发图 / RGB 预览 |
| Smoothing ▼ | 逐像素拟合前的平滑（None / 5 / 9 / 15 / 25 点） |
| Denoise ▼ | 对工作数据去噪（SG 11/21 点、PCA 4/8/16 主成分） |
| Min / Max WL | 积分波段滑块，导入后自动设为文件波长范围 |
| Select ROI | 进入框选模式，然后在主图上点两个对角点 |
| Analysis ▼ + Open | 线扫 / ROI 平均谱 / 趋势拟合面板 |
| Export ▼ + Export | 分析报告 xlsx / 光谱立方体 mat-h5 / 出版级图 |

---

## 5. 常用操作

### 看某个像素的光谱
**直接在左上主图上点一下**，右上即显示该像素完整光谱。

### 点击光谱自动拟合（复刻 ODEMIS）
**在右上或右下光谱图上点一下**，自动完成多峰拟合并标注：

- 原光谱：蓝色实线，保持不动
- 拟合曲线：深灰虚线叠加
- 各分量：彩色点线分开画
- 每个峰标注 **中心波长 / FWHM / 峰强度**
- 中心位置画垂直虚线
- 标题显示分量数与 R²

峰数由 BIC 准则自动决定，单峰不会被拆成多个。

### 框 ROI
1. 点右侧 `Select ROI`
2. **在左上主图上**点第一个角
3. 点对角

框好后左下 ROI 图立刻显示该区域，之后 ROI 图下方所有按钮只作用于该区域。

### 主图和 ROI 同时看不同映射
两处按钮完全独立。例如：

```
主图点 [Peak WL]  → 看整体峰位分布
ROI 图点 [FWHM ▼] → 看局部宽度分布
```

两者同时显示，互不覆盖。

### 线扫
右侧 Analysis 选 `Line scan` → 点 `Open` → **在主图上点两个点**。

弹出窗口给：沿线积分强度、峰值/质心漂移、光谱瀑布图。

### 去噪
右侧 `Denoise` 下拉。作用于**工作副本**，原始数据不动，随时切回 Off。

注意：PCA 会压低弱峰，做定量比较前确认档位（状态栏会显示）。

### 趋势 / 温度依赖拟合
右侧 Analysis 选 `Trend / fit panel` → `Open`。

1. 主窗口框好 ROI
2. 面板里填激励值（电压 V 或温度 K）
3. 点 `Add current ROI` 累加一个点
4. 换 ROI 或换文件重复，攒够 4 点以上
5. 选拟合类型 → `Fit`

| 拟合 | 只对什么有意义 |
| --- | --- |
| Varshni | 峰值能量 vs **温度** |
| Arrhenius | 发光强度 vs **温度** |
| Linear / Quadratic / Power | 峰值能量 vs **加速电压** |

填电压却用 Varshni/Arrhenius，数学上能算出来但**没有物理含义**。

---

## 6. 结果可信度自检

除了数值，务必用这两招核查：

**① 看 R2 映射**：切到 `R2`，值低于 0.4 的区域说明单峰模型不适用，那里的 FWHM 不可信。

**② 对照 SEM 图**：右侧 Display Mode 切到 `SEM Survey`，确认 CL 亮区与样品结构对得上。

软件对拟合做了物理过滤：

- 宽度超过光谱窗口一半 → 判为无效（显示 0）
- R² 低于 0.4 → 判为无效

所以 FWHM 图上出现 0 值不一定是没信号，也可能是拟合失败。

---

## 7. 特殊数据

### 角分辨（AR）
导入页名为 `Angle-resolved` 的文件时：

- 自动识别，状态栏标 `angle-resolved dataset`
- 这类文件 OME 元数据里**没有波长标定**，波长轴用**通道序号**（1…N）
- 峰值图自动改名 **Peak Channel**，不用可见光色图
- 状态栏标 `spectral axis uncalibrated (channel index)`
- 线扫距离用角度单位，出版图不画 µm 比例尺

要真实能量/波长必须**外部标定**（如汞灯、氘灯已知谱线）。软件不会替你编波长轴。

### 大文件
立方体超过预算（空闲物理内存 25%，上限 1.5 GB）时自动降采样：先按波长隔帧，再按空间抽取。会弹警告并记录 `subsampled` / `wavelengthStride` / `spatialScale`。

实测：

| 文件 | 页数 | 立方体 | 结果 |
| --- | --- | --- | --- |
| 4.2kV | 1027 | 100×100×1024 | 完整读取，2.5 秒 |
| 6kV 75×75 | 1027 | 75×75×1024 | 完整读取，2 秒 |
| CL 10kV hole255nm | 2565 | 4×4×2560 | 完整读取，7 秒 |
| AR AlGaN side view | 1753 | 1080×1100×725 | 完整读取，73 秒 |
| AR AlGaN MQW | 2159 | 1080×1100×2156 | 降采样到 539 帧 |

跑大文件前关掉其它占内存程序。

---

## 8. 常见坑

1. **ROI 和线扫都在左上主图上点**，不是左下 ROI 图。
2. **点 ROI 按钮前必须先框 ROI**，否则提示 No ROI Selected。
3. **改波长滑块后**，只有 Intensity 和 Ratio 自动重算；其它映射要重新点一次按钮。
4. **PCA 去噪改变定量值**，比较前确认档位。
5. **AR 的通道号不是波长**，别当 nm 用。
6. **FWHM 图上的 0** 可能是拟合失败，不是没信号。
7. **大文件读得慢是正常的**，2159 页 AR 要 2–3 分钟。

---

## 9. 出错信息对照

| 报错 | 含义 | 怎么办 |
| --- | --- | --- |
| `odemis:noSpectralData` | 文件没有光谱页，是纯成像数据 | 换文件 |
| `odemis:notSpectralStack` | 页名既无 Spectrum 也无 Angle-resolved | 换文件 |
| `odemis:noWavelengthAxis` | 有光谱页但波长元数据对不上 | 软件拒绝编造，需检查文件 |
| Mapping Failed | 通常是 ROI 框到图像外 | 重框一次 |
| Could not fit this spectrum | 光谱点太少或无清晰峰 | 换像素或换文件 |
| 内存不足 | 文件超出可用内存 | 关掉其它程序，或接受自动降采样 |

退出所有窗口：`close all force`