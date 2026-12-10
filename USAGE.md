# 使用指南

配套英文 README 的实操说明。基于 MATLAB R2025b 实测。

## 1. 启动

```matlab
addpath('D:\文件\厦门大学\SSLAB课题组\仿真\3DCL\Simulation_GPU\odemis-tiff-analyser')
Odemis_Tiff_Analyser
```

每次新开 MATLAB 都要执行 `addpath`，或者用 `pathtool` 把目录永久加入搜索路径。

## 2. 界面速览

```
┌─────────────────────┬─────────────────────┬──────────────────┐
│ 左上：强度图         │ 右上：该像素光谱      │ Visualization    │
│ [ImportTIFF][SaveData]│ [SaveExcel]        │ Options 面板 ↓    │
├─────────────────────┼─────────────────────┤  Display Mode    │
│ 左下：ROI 映射       │ 右下：ROI 平均光谱    │  Mapping         │
│ [Original][FWHM]...  │ [SaveExcel]        │  Smoothing       │
│ [SaveTIFData]       │                     │  Min/Max WL 滑块  │
└─────────────────────┴─────────────────────┴──────────────────┘
底部状态栏：显示当前数据状态、AR 提示、去噪提示
```

## 3. 标准流程（六步）

### 第 1 步：导入
点**左上图**下方的 `ImportTIFF`，选 `.ome.tiff` 文件。

导入成功后：
- 左上图显示波段积分强度图
- 两个波长滑块自动设为该文件的实际波长范围（不是固定 400–800）
- 弹窗提示页数、波长数、范围
- 底部状态栏更新

### 第 2 步：选显示图层（可选）
右侧 `Display Mode` 下拉：

| 选项 | 显示内容 |
| --- | --- |
| CL Band Intensity | CL 光谱在所选波段的积分强度（默认），随滑块变化 |
| SEM Survey (as acquired) | 原机采集的 SEM 巡视图 |
| SEM Concurrent | 并发采集的 SEM 图 |
| Composited Preview | 8-bit RGB 预览图 |

导入文件若没有对应图层，该项会显示 `(not available)`，不报错。

### 第 3 步：设波段
拖 `Min WL` / `Max WL` 滑块选积分波段。

**注意**：改滑块只有 `intensity` 和 `band_ratio` 两种映射会自动重算；其它映射需要重新选一次下拉项。

### 第 4 步：框 ROI
点右侧 `Select ROI`，然后**在左上图上点两个对角点**。

- 第一次点击放一个点，第二次点击后自动成框
- 框好之后左下 `ROI Mapping` 立刻显示该区域
- 想重框就再点一次 `Select ROI`

**常见错误**：在左下 ROI 图上点——那里点不动，ROI 只在左上图定义。

### 第 5 步：选映射类型
映射按钮就在**两张图各自的下方**，主图和 ROI 图可以各选各的、互不影响。

每张图下方三行：

```
[Intensity][Peak WL][Peak Int][Centroid]
[Ratio][Integ][R2][FWHM ▼]
[Color ▼][ImportTIFF/—][Export ▼]
```

- **FWHM ▼** 合并了三种算法：half-max / Gaussian / Lorentzian
- **Color ▼** 独立选颜色轴：Visible(380-780) / Parula / Turbo / Jet / HSV / Gray / Hot / Bone
- **Export ▼** 合并了保存入口（图片/数据 或 OME-TIFF）

点 `Peak WL` 让主图显示峰值波长，同时在 ROI 图点 `FWHM` 选高斯——两张图会同时显示不同映射。

按钮对应的 7 种映射 + FWHM 三选：

| 按钮 | 物理量 | 说明 |
| --- | --- | --- |
| Intensity | 波段积分强度 | 跟随波长滑块 |
| Peak WL | 峰值波长 | 配 Visible 色图即真彩 |
| Peak Int | 峰值强度 | 全谱最大计数 |
| Centroid | 光谱质心 | 加权平均波长 |
| Ratio | 两段波段比 | 默认按滑块区间对半分 |
| Integ | 全谱积分 | 与 Intensity 不同，固定全波段 |
| R2 | 高斯拟合优度 | 0–1，判断拟合可信度 |
| FWHM ▼ | 半高宽 | 三选：half-max / Gaussian / Lorentzian |

颜色轴独立选择，不再和映射绑定：

| 颜色 | 用途 |
| --- | --- |
| Visible (380-780) | 仅 Peak WL 生效，物理真彩，越界值用 UV/IR 端色带标注 |
| Parula / Turbo / Jet / HSV / Gray / Hot / Bone | 任意映射通用 |

**性能提示**：FWHM Gaussian 每像素约 0.35 ms，75×75 全图要 1–2 秒；FWHM half-max 是瞬间完成。先看 half-max 再决定要不要精拟合。

### 第 6 步：定量分析
点右侧 `ROI Avg Spectrum`，弹出平均光谱窗口：

- 均值曲线 + ±1σ 阴影带 + 中位数
- 多峰拟合曲线与各分量
- 下方文字给出：峰位、质心、半高宽、单峰/多峰拟合结果、各峰中心与面积

## 4. 每个功能怎么用

### 点测单个像素光谱
**在左上图点任意一点**（不按任何按钮），右上图即显示该点的完整光谱。

### 线扫
点 `Line Scan`，在左上图点两个点定一条线。弹出窗口给三项：
- 沿线积分强度曲线
- 沿线峰值波长与质心漂移
- 光谱瀑布图（横轴距离、纵轴波长）

距离单位按采集像素尺寸换算成 nm；AR 数据则标为角度单位。

### 去噪
右侧 `Denoise` 下拉：

| 选项 | 说明 |
| --- | --- |
| Off | 关闭，用原始数据 |
| Savitzky-Golay 11p / 21p | 光谱方向多项式平滑 |
| PCA 4 / 8 / 16 comp | 对整个数据立方做主成分重建 |

去噪作用于**工作副本**，原始数据不动，随时可切回 Off。

**注意**：PCA 会压低弱峰，做定量比较前先记下当前档位（状态栏会显示）。

### 平滑（Smoothing）
与 Denoise 不同：`Smoothing` 只影响**逐像素拟合**（FWHM 类映射）前的预处理，不改显示数据。

### 导出
| 按钮 | 产物 |
| --- | --- |
| `SaveData`（各图下方） | 单张图：PNG/JPG/FIG/MAT/XLSX/PDF/EPS/SVG |
| `SaveExcel`（光谱图下方） | 光谱曲线转 Excel |
| `SaveTIFData`（左下图下方） | ROI 导出为 ODEMIS 可读的 OME-TIFF |
| `Export Report` | 多工作表 Excel：概览/平均谱/指标/峰表/线扫/映射 |
| `Export Cube (.mat/.h5)` | 整个数据立方，供 Python(h5py)/MATLAB 后续处理 |
| `Publication Figure` | 出版级图，600 dpi，带真实比例尺 |

### 趋势拟合（Trend / Fit Panel）
用于激励依赖或温度依赖分析：

1. 在主窗口框好 ROI
2. 打开 `Trend / Fit Panel`
3. 在 `Excitation` 填入激励值（加速电压 V 或温度 K）
4. 点 `Add current ROI` 累加一个数据点
5. 换 ROI 或换文件重复，攒够点
6. 选拟合类型点 `Fit`

| 拟合 | 适用场景 | 公式 |
| --- | --- | --- |
| Varshni | 峰值能量 vs **温度** | E(T) = E0 − αT²/(T+β) |
| Arrhenius | 发光强度 vs **温度** | I(T) = I0/(1+C·e^(−Ea/kT)) |
| Linear / Quadratic / Power | 峰值能量 vs **加速电压** | 多项式或幂律 |

**重要**：Varshni 和 Arrhenius 是温度定律。填加速电压时用这两个，数学上能出数但没有物理含义——填电压请用 Linear/Power。

## 5. 点击光谱自动拟合

**在任一光谱图上点一下**，自动完成多峰拟合并标注（复刻 ODEMIS 效果）：

- 原光谱保持蓝色实线不变
- 拟合曲线用深灰虚线叠加
- 各分量用彩色点线分别画出
- 每个峰标注 **中心波长 / FWHM / 峰强度**
- 中心位置画垂直虚线
- 标题显示分量数与 R²

峰数由 BIC 准则自动选择，单峰不会被拆成多个。实测：单峰合成谱正确识别为 1 峰；三峰合成谱精确恢复 450/25、520/40、610/70（R²=1.00000）。

## 6. 关于拟合失败

FWHM 类映射对每个像素单独做**单峰**拟合。若该像素光谱实际是多峰（近带边 + 缺陷带），单峰拟合会失败。

软件主动剔除这类失败结果：

- 拟合宽度超过光谱窗口一半 → 无效
- 拟合 R² 低于 0.4 → 无效

无效像素显示为 0（映射图上最暗色）。6kV 文件实测：

| 映射 | 修复前最大 FWHM | 修复后 |
| --- | --- | --- |
| FWHM Gaussian | 300.6 nm | 60.9 nm |
| FWHM Lorentzian | 418.1 nm | 57.6 nm |

要分析这类多峰光谱，用**点击光谱自动拟合**拿多峰分解结果。

## 6. 角分辨（AR）数据

导入 `Angle-resolved` 页的文件时：

- 自动识别为 AR 模式，状态栏标 `angle-resolved dataset`
- 这类文件的 OME 元数据里**没有波长标定**，所以波长轴用**通道序号**（1…N）
- 峰值图自动改名为 **Peak Channel**，不用可见光色图
- 状态栏标 `spectral axis uncalibrated (channel index)`
- 线扫距离用角度单位，出版图不画 µm 比例尺

**要得到真实能量/波长，必须外部标定**（例如用已知谱线的汞灯或氘灯）。软件不会替你编一个波长轴。

## 7. 大文件

数据立方超过预算（空闲物理内存 25%，上限 1.5 GB）时自动降采样：

- 先按波长轴隔帧采样（每 N 帧取 1 帧）
- 仍超预算则再在空间轴整数抽取

会弹警告，并把 `subsampled` / `wavelengthStride` / `spatialScale` / `frameIndices` 记进数据。

实测参考：

| 文件 | 页数 | 立方体 | 结果 |
| --- | --- | --- | --- |
| 4.2kV | 1027 | 100×100×1024 | 完整读取，2.5 秒 |
| CL 10kV hole255nm | 2565 | 4×4×2560 | 完整读取，7 秒 |
| AR AlGaN side view | 1753 | 1080×1100×725 | 完整读取，73 秒 |
| AR AlGaN MQW | 2159 | 1080×1100×2156 | 降采样到 539 帧 |

跑大文件前建议关掉其它占内存的程序。

## 8. 常见坑

1. **ROI 和线扫都在左上图点**，不是左下 ROI 图。
2. **改波段滑块后，非 intensity 映射要重选**。
3. **`Select ROI` 之后 Mapping 才作用于 ROI 区域**；没框 ROI 时 Mapping 作用于全图。
4. **PCA 去噪会改变定量值**，比较前确认档位。
5. **AR 数据的通道号不是波长**，别直接当 nm 用。
6. **导入纯 SEM 成像文件会报错**，这是设计行为——那类文件没有光谱维。
7. **大文件读得慢是正常的**，2159 页 AR 要 2–3 分钟。

## 9. 出错时怎么办

- 导入报 `noSpectralData`：这个文件没有光谱页，是纯成像数据。
- 导入报 `notSpectralStack`：页名里既没有 Spectrum 也没有 Angle-resolved，无法判断是光谱数据。
- 导入报 `noWavelengthAxis`：有光谱页但波长元数据数量对不上，软件拒绝编造。
- 映射报 `Mapping Failed`：通常是 ROI 框到了图像外，重框一次。
- 想退出所有窗口：`close all force`