# 【真我】刻印：PRC 国家任务设计草案 v2

日期：2026-12-12
状态：设计稿，待确认后实现
命名规范：任务统一为“XX”的挑战；祝福统一为“XX”的祝福

## 一、参考配置

参考 mod：

- D:/SteamLibrary/steamapps/workshop/content/394360/3800850717

该 mod 的 PRC 核心圈配置：

| 席位 | 成员 | 方向 |
|---|---|---|
| 1 | 周恩来 | 政治、统战、外交 |
| 2 | 刘伯承 | 军事理论、装甲 |
| 3 | 彭德怀 | 游击、运动战 |
| 4 | 朱德 | 红军、正规化 |
| 5 | 刘少奇 | 党建、土地改革 |
| 6 | 邓小平 | 经济、工业 |
| 7 | 陈云 | 财政、工业 |

另有毛泽东作为核心领袖（不占普通席位）。

该 mod 的实现方式：

- focus_inlay_window 显示 7 席核心圈；
- 成员通过国策任命，获得 PRC_IC_<member> 系列精神；
- 每位成员有独立国策链与自动完成事件；
- 自动完成由 PRC_IC_auto_focus 事件链推进。

问题：该 mod 的自动完成主要排在内战结束后的 PRC_dfh_tys 之后，时间太晚。
我们的 PRC 版需要把核心圈与自动完成提前到 1941.6 内战之前，让它们在决战前发挥作用。

## 二、PRC 版核心圈

### 席位与初始状态

- 毛泽东为核心领袖，始终在核心圈中央。
- 初始核心圈在 PRC_zyzzjkdhy（中央政治局扩大会议）后解锁。
- 初始成员：周恩来、刘伯承（2 席）。
- 其余成员通过任务奖励加入。
- 最终 7 席全部解锁。

### 并行自动完成国策

- 每位核心成员绑定一条“历史主线 focus 链”。
- 每位成员有独立计时器，每隔固定天数自动完成其链中的下一个未完成 focus。
- 多名成员同时工作，因此核心圈越完整，每月自动完成的国策越多。
- 自动完成不占用玩家手动 focus 槽；玩家可继续手动选择其他国策。
- 如果目标 focus 前置未满足，该成员等待，不跳过、不报错。
- 任务奖励主要增加成员数、减少自动完成间隔，而不是给数值 buff。

变量草案：

- PRC_TS_member_1..7：成员是否加入
- PRC_TS_member_timer_1..7：每位成员的自动完成倒计时
- PRC_TS_member_index_1..7：当前链内进度
- PRC_TS_auto_interval：基础间隔，初始 30 天
- PRC_TS_task / PRC_TS_done_1..5

## 三、五个任务与时间线

核心原则：

- 前四个任务的开启条件都在 1941.6 内战之前或内战开始时；
- 内战是核心决战节点；
- 最后一个任务只承担建国收尾，不把大量解锁放在战后。

| # | 任务 | 开启时间/条件 | 完成条件 | 核心奖励 |
|---|---|---|---|---|
| 1 | “星火”的挑战 | PRC_zyzzjkdhy 完成 | PRC_xhrzrj 或 PRC_xxzh_kyly | 朱德、彭德怀加入；4 席并行 |
| 2 | “抗日”的挑战 | 完成“星火”；对日交战 | PRC_chi_jiu_kang_zhan | 刘少奇、邓小平加入；6 席并行 |
| 3 | “整风”的挑战 | 完成“抗日”；1940 后 | PRC_zheng_feng_yun_dong 且 1941.6 前 | 陈云加入；7 席并行；间隔 25 天 |
| 4 | “决战”的挑战 | 1941.6 后与 CHI 交战 | PRC_jie_fang_quan_zhong_guo / CHI 投降 | 内战国策每日自动完成；决战加速 |
| 5 | “建国”的挑战 | 内战期间控制南京/北京 | PRC_cpc_new_china | 全员常驻；自动完成永久加速 |

### 1. “星火”的挑战

开启：

- PRC；
- 完成 PRC_zyzzjkdhy（核心圈解锁）；
- 核心圈初始 2 人：周恩来、刘伯承。

自动链：

- 周恩来链：统战、联络共产国际、对外宣传
- 刘伯承链：军事理论、装甲、战术

完成：

- 完成 PRC_xhrzrj 或 PRC_xxzh_kyly；
- 控制敦煌及周边核心根据地。

奖励：“星火”的祝福

- 朱德、彭德怀加入核心圈；
- 核心圈扩展到 4 席；
- 4 条国策链并行自动完成。

### 2. “抗日”的挑战

开启：

- 已完成“星火”；
- 已与日本交战或进入全面抗战阶段。

自动链：

- 朱德链：红军建设、正规化、指挥架构
- 彭德怀链：游击战、运动战、诱敌深入

完成：

- 完成 PRC_chi_jiu_kang_zhan 或 PRC_yun_dong_zhan；
- 仍在抗日战争中。

奖励：“抗日”的祝福

- 刘少奇、邓小平加入核心圈；
- 核心圈扩展到 6 席；
- 自动完成间隔 30 → 25 天。

### 3. “整风”的挑战

开启：

- 已完成“抗日”；
- 时间在 1940 年之后；
- 内战尚未爆发。

自动链：

- 刘少奇链：党建、基层、土地政策
- 邓小平链：经济、工业、根据地建设

完成：

- 完成 PRC_zheng_feng_yun_dong；
- 必须在 1941.6.1 前完成，否则任务失败并进入冷却，可重试。

奖励：“整风”的祝福

- 陈云加入核心圈；
- 核心圈扩展到 7 席；
- 自动完成间隔 25 → 20 天；
- 若在 1941.6 前完成，获得“先手”标记：内战前 90 天自动完成间隔再减半。

### 4. “决战”的挑战

开启：

- 已完成“整风”；
- 1941.6 后 CHI 对 PRC 宣战（AI_CHI_war_PRC 触发）。

自动链：

- 全部 7 名成员同时运行，覆盖军事、政治、经济、情报；
- 内战国策优先：PRC_War_of_Liberation、PRC_guo_gong_nei_zhan、PRC_ren_min_zhan_zheng、PRC_zhan_lue_jin_gong、PRC_jie_fang_quan_zhong_guo。

完成：

- 完成 PRC_jie_fang_quan_zhong_guo；
- 或 CHI 投降/被消灭。

奖励：“决战”的祝福

- 内战期间（与 CHI 交战）所有核心成员自动完成间隔为 1 天；
- 核心圈成员在战争期间不会离队；
- 内战结束后恢复常规间隔。

说明：这是核心决战节点，奖励在战争中使用，不是战后才生效。

### 5. “建国”的挑战

开启：

- 已完成“决战”的主要目标（PRC 已控制南京或北京）；
- 不要求 CHI 完全投降，可以在内战末期开启。

完成：

- 完成 PRC_cpc_new_china；
- 控制北京、南京等核心城市。

奖励：“建国”的祝福

- 7 名核心成员全部常驻；
- 自动完成间隔永久 15 天；
- 所有成员链完成后自动停止，避免重复完成。

## 四、核心圈 UI

沿用参考 mod 的 focus_inlay_window 形式：

- 7 个席位，中央为毛泽东；
- 未加入成员显示锁定肖像；
- 已加入显示成员肖像、当前自动链目标、倒计时；
- 在内战期间高亮显示“决战加速”。

肖像优先使用基础 PRC 角色资源：

- GFX_portrait_prc_mao_zedong
- GFX_portrait_MAO_Zhou_enlai
- GFX_portrait_PRC_liu_bocheng_small
- GFX_portrait_PRC_peng_dehuai_small
- GFX_portrait_MAO_Zhu_de
- GFX_portrait_MAO_Liu_Shaoqi
- GFX_portrait_PRC_deng_xiaoping_small
- GFX_portrait_MAO_Chen_Yun

实现时如果基础资源不足，再从 3800850717 的 PRC_IC 肖像中补充。

## 五、实现位置

全部放在兼容层：

- compat/BH3_TrueSelf/common/decisions/PRC_TS_challenges.txt
- compat/BH3_TrueSelf/common/scripted_effects/PRC_TS_effects.txt
- compat/BH3_TrueSelf/common/scripted_triggers/PRC_TS_triggers.txt
- compat/BH3_TrueSelf/common/on_actions/BH3_TS_on_actions.txt（追加 PRC daily/monthly）
- compat/BH3_TrueSelf/common/focus_inlay_windows/PRC_TS_inner_circle.txt
- compat/BH3_TrueSelf/interface/PRC_TS_inner_circle.gui
- compat/BH3_TrueSelf/common/ideas/BH3_TS_blessings.txt（追加 PRC 祝福）
- compat/BH3_TrueSelf/localisation/...

不改主 mod，不改 帝国雄心 的 PRC 国策文件。

## 六、需要确认

1. 7 名核心圈成员是否按参考 mod：周恩来、刘伯承、彭德怀、朱德、刘少奇、邓小平、陈云？
2. 五个任务名是否采用：星火 / 抗日 / 整风 / 决战 / 建国？
3. 自动完成间隔 30 → 25 → 20 → 内战每日 → 永久 15 天，是否合适？
4. 任务 4“决战”奖励内战期间每日自动完成，是否过强？是否改为 7 天？
5. 核心圈 UI 是否直接做 inlay window，还是先做决议面板？
