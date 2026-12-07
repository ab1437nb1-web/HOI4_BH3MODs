# BH3 / HOI4 性能对比实验工具包

本目录包含：

| 文件 | 作用 |
|---|---|
| BH3_HOI4_PerfMon.ps1 | 系统资源采样器：按固定间隔记录 hoi4.exe 的 CPU、内存、线程、句柄、IO、页面错误，以及系统 CPU、每个逻辑 CPU 核心的占用、内存、磁盘 |
| run_perfmon.cmd | 双击启动采样器（默认等待 hoi4.exe） |
| ../BH3_PerfRecorder | 记录 mod：每游戏日 00 时向 logs/game.log 写一行 BH3_PERF day |

## 一、安装记录 mod

1. 将 tools/BH3_PerfRecorder 复制到：
   Documents/Paradox Interactive/Hearts of Iron IV/mod/BH3_PerfRecorder
2. 在 Documents/Paradox Interactive/Hearts of Iron IV/mod/ 放置
   BH3_PerfRecorder.mod（内容见安装目录）。
3. 启动器 playset 启用「BH3 Perf Recorder」。

仓库中的 tools/BH3_PerfRecorder 已复制到本机 Documents mod 目录。

## 二、开始采样

先启动采样器，再启动游戏：

    .\BH3_HOI4_PerfMon.ps1 -WaitForProcess -ExitOnProcessExit

默认参数：

- 目标进程：hoi4
- 采样间隔：2 秒
- 输出目录：Documents/Paradox Interactive/Hearts of Iron IV/logs
- 输出文件：BH3_perfmon_<时间戳>.csv + .system.txt
- CPU 核心数自动读取（本机 24 逻辑核则生成 core_0_pct ... core_23_pct）
- 不记录 GPU（HOI4 优化瓶颈在 CPU，GPU 采样已移除）

常用：

    # 固定 10 分钟
    .\BH3_HOI4_PerfMon.ps1 -WaitForProcess -ExitOnProcessExit -DurationSeconds 600

    # 只采样已运行的 hoi4，5 秒后停止（调试用）
    .\BH3_HOI4_PerfMon.ps1 -DurationSeconds 5

## 三、CSV 字段

基础字段：

- timestamp_local：本地时间 ISO 格式
- elapsed_s：相对采样开始的秒数
- event：START / SAMPLE / END / WAITING / NO_PROCESS
- pid：hoi4 进程 id
- proc_cpu_pct：进程 CPU，按逻辑核总数归一化（24 逻辑核时 100% = 占满 24 核）
- proc_cpu_total_s：进程累计 CPU 秒
- proc_ws_mb / proc_private_mb：工作集 / 私有内存
- proc_threads / proc_handles：线程数 / 句柄数
- proc_io_read_kbps / proc_io_write_kbps：进程读写 IO
- proc_pagefaults_ps：页错误/秒
- sys_cpu_pct / sys_avail_mb / sys_commit_mb：系统 CPU、可用内存、提交内存
- disk_read_kbps / disk_write_kbps：整机磁盘读写

每核心字段：

- core_0_pct ... core_N_pct：第 0..N 个逻辑 CPU 核心的占用率（系统级，来自 Win32_PerfFormattedData_PerfOS_Processor）

> 判断插件是否改善多核利用，重点看：
> - 各 core_N_pct 是否更均匀、是否同时出现多个高占用核心
> - 是否存在单核 100% 而其他核空闲（HOI4 主线程瓶颈的典型形态）
> - 平均活跃核心数 = 核心占用 > 10% 的个数

## 四、实验步骤（A/B）

1. 固定存档、固定国家、固定初始日期、固定速度（建议 Speed 5）、固定游戏天数（如 30 天）。
2. 关闭其他高占用程序，记录一次「无优化插件」运行：
   - 启动采样器 → 启动游戏 → 载入存档 → 记下起始游戏时间 → 运行固定天数 → 退出；
   - 得到 CSV 与 logs/game.log 中的 BH3_PERF day 行。
3. 安装/启用优化插件后重复同样流程。
4. 对比指标：
   - 每游戏日现实耗时（BH3_PERF day 行时间差 / 游戏日差，或插件 days.csv）
   - 日吞吐 = 游戏天数 / 现实分钟
   - 平均/峰值进程 CPU、工作集、私有内存、句柄/线程、IO
   - 每核心占用分布：活跃核心数、最高核占用、是否存在单核瓶颈
   - 自动存档时刻的磁盘写入与帧时间
5. 建议每个配置跑 2-3 次取中位数。

## 五、日志格式

logs/game.log 中：

    [21:30:12][1941.12.26.24]: [21:30:12][1941.12.26.24]: BH3_PERF day 1941年12月26日

- 第一个 [21:30:12]：现实时间
- 第一个 [1941.12.26.24]：游戏日期 + 小时
- 行内重复前缀是 HOI4 日志系统自身格式，不影响解析。

## 六、注意事项

- 采样器会读取性能计数器；可能被杀软/EDR 误报（PowerShell 脚本行为正常）。
- -WaitForProcess 会一直等待 hoi4.exe；-ExitOnProcessExit 会在游戏退出后自动停止。
- 需要 PowerShell 5.1+；建议以普通用户运行即可。
