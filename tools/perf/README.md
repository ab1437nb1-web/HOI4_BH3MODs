# BH3 / HOI4 性能对比实验工具包

本目录包含：

| 文件 | 作用 |
|---|---|
| BH3_HOI4_PerfMon.ps1 | 系统资源采样器：按固定间隔记录 hoi4.exe 的 CPU、内存、线程、句柄、IO、页面错误，以及系统 CPU/内存/磁盘（可选 GPU） |
| run_perfmon.cmd | 双击启动采样器（默认等待 hoi4.exe） |
| ../BH3_PerfRecorder | 记录兼用 mod：每游戏日 00 时向 logs/game.log 写一行 BH3_PERF day |

## 一、安装记录 mod

1. 将 `tools/BH3_PerfRecorder` 复制到：
   `Documents/Paradox Interactive/Hearts of Iron IV/mod/BH3_PerfRecorder`
2. 在 `Documents/Paradox Interactive/Hearts of Iron IV/mod/` 放置
   `BH3_PerfRecorder.mod`（内容见安装目录）。
3. 启动器启用「BH3 Perf Recorder」。

仓库中的 `tools/BH3_PerfRecorder` 已复制到本机 Documents mod 目录。

## 二、开始采样

先启动采样器，再启动游戏：

```powershell
.\BH3_HOI4_PerfMon.ps1 -WaitForProcess -ExitOnProcessExit
```

默认参数：

- 目标进程：`hoi4`
- 采样间隔：2 秒
- 输出目录：`Documents/Paradox Interactive/Hearts of Iron IV/logs`
- 输出文件：`BH3_perfmon_<时间戳>.csv` + `.system.txt`
- 不含 GPU（加 `-IncludeGpu` 才采集 GPU，采样会变慢）

常用：

```powershell
# 固定 10 分钟
.\BH3_HOI4_PerfMon.ps1 -WaitForProcess -ExitOnProcessExit -DurationSeconds 600

# 含 GPU
.\BH3_HOI4_PerfMon.ps1 -WaitForProcess -ExitOnProcessExit -IncludeGpu

# 只采样已运行的 hoi4，5 秒后停止（调试用）
.\BH3_HOI4_PerfMon.ps1 -DurationSeconds 5 -IncludeGpu
```

## 三、实验步骤（A/B）

1. 固定存档、固定国家、固定初始日期、固定速度（建议 Speed 3 或 5）、固定游戏天数（如 30 天）。
2. 关闭其他高占用程序，记录一次「无优化插件」运行：
   - 启动采样器 → 启动游戏 → 载入存档 → 记下起始游戏时间 → 运行固定天数 → 退出；
   - 得到 CSV 与 `logs/game.log` 中的 BH3_PERF 行。
3. 安装/启用优化插件后重复同样流程。
4. 对比指标：
   - **每游戏小时现实耗时** = 相邻 BH3_PERF 行的现实时间差（日志前缀 HH:MM:SS）/ 游戏小时差；
   - **日吞吐** = 游戏天数 / 现实分钟；
   - 平均/峰值进程 CPU、工作集、私有内存、句柄/线程、IO；
   - 自动存档时刻的磁盘写入与帧时间（CSV 时间对齐）。
5. 建议每个配置跑 2-3 次取中位数。

## 四、日志格式

`logs/game.log` 中：

```
[21:30:12][1941.12.26.24]: [21:30:12][1941.12.26.24]: BH3_PERF tick 1941年12月26日
```

- 第一个 `[21:30:12]`：现实时间
- 第一个 `[1941.12.26.24]`：游戏日期 + 小时
- 行内重复前缀是 HOI4 日志系统自身格式，不影响解析。

## 五、注意事项

- 采样器会读取性能计数器；可能被杀软/EDR 误报（PowerShell 脚本行为正常）。
- `-WaitForProcess` 会一直等待 hoi4.exe；`-ExitOnProcessExit` 会在游戏退出后自动停止。
- GPU 计数器依赖显卡驱动；若无 GPU 计数器，GPU 列留空，不影响其他数据。
- 需要 PowerShell 5.1+；建议以普通用户运行即可。
