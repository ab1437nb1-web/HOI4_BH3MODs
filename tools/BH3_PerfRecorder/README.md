# BH3 Perf Recorder

记录 mod：每游戏日 00 时向 logs/game.log 写一行：

[现实时间][游戏日期时间]: ... BH3_PERF day [游戏日期文本]

HOI4 没有 on_hourly on_action；因此采用每日记录。
小时级/每日耗时请结合优化插件的 plugins/hoi4_perf_accel_days.csv 与 hoi4_perf_accel_summary.txt 使用。

## 安装

1. 本目录复制到 Documents/Paradox Interactive/Hearts of Iron IV/mod/BH3_PerfRecorder
2. BH3_PerfRecorder.mod 放到 Documents/Paradox Interactive/Hearts of Iron IV/mod/BH3_PerfRecorder.mod
3. 启动器 playset 启用。

## 日志示例

[21:30:12][1941.12.26.24]: [21:30:12][1941.12.26.24]: BH3_PERF day 1941年12月26日

第一个 [21:30:12] 是现实时间，第一个 [1941.12.26.24] 是游戏日期+小时。
