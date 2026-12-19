# BH3 真我刻印 · 实现记录

最后更新：2026-12-19
当前状态：代码实现已落地；2026-12-19 静态校验通过；待游戏内实机验证。

进度与待办看板见 [BH3_真我刻印_进度.md](BH3_真我刻印_进度.md)；当前设计规则见 [BH3_真我刻印_PRC任务设计.md](BH3_真我刻印_PRC任务设计.md) 与 [BH3_真我刻印_德国任务设计.md](BH3_真我刻印_德国任务设计.md)。

本文件只记录当前实现；早期按日期堆叠、彼此覆盖的 PRC 流水记录已归并到本文与进度看板，历史版本可查 `git log`。

## 一、架构与加载顺序

【真我】刻印全部放在独立兼容层 `compat/BH3_TrueSelf`，不改主 mod，也不改 帝国雄心 的国策文件。

- 仓库路径：`compat/BH3_TrueSelf`
- 游戏安装路径：`Documents/Paradox Interactive/Hearts of Iron IV/mod/BH3_TrueSelf`
- 加载顺序（从先到后）：
  1. 帝国雄心：拓展（德国重置，3672464695）
  2. BH3 主 mod
  3. ER 相关 mod
  4. BH3_TrueSelf 兼容层（必须最后）

## 二、当前实现范围

| 模块 | 内容 |
|---|---|
| 德国 5 任务 | 铁血 / 闪电 / 公海 / 东方 / 同盟 |
| PRC 5 任务 | 星火 / 整风 / 经营 / 决战 / 远征 |
| PRC 核心圈 | 32 项开启前置 + 根国策 + 7 名成员七列排版 + 21 个 70 天专属国策 + 21 个核心圈精神 + 7 个专长精神 |
| PRC 后期新组 | 东方红后续组 14 项 + 战时组 22 项（按分支线归属成员） |
| PRC 互斥路线 | 土地政策 / 军队建设 / 教育 |
| PRC 远征 | 空军 8 段（第十二轮重做数值）、海军 8 段、原版和平收回台湾、原版反法西斯战争、各 2 制造商/军种顾问/总司令 |

## 三、PRC 实现要点

### 3.1 开启门槛与槽位

- `common/scripted_triggers/PRC_TS_triggers.txt`：
  - `PRC_TS_core_circle_prereqs` 检查 31 项开启前置（不含 `PRC_zyzzjkdhy`）；
  - `PRC_TS_core_circle_minimum` 再加 `PRC_zyzzjkdhy`，共 32 项；
  - `PRC_TS_holds_3_key_states` 检查 5 个要点州任取 3 个（10 种组合）。
- “星火”的 `available` 用 31 项门槛；32 项全完成后 `PRC_TS_daily` 自动 `complete_national_focus = PRC_TS_circle_root`。
- **前三个任务的奖励统一为槽位**：`PRC_TS_slots` 在 `PRC_TS_daily` 中按任务完成变量 `PRC_TS_done_3` → 7、`PRC_TS_done_2` → 4、`PRC_TS_done_1` → 2 重算；不再按 `PRC_zyzzjkdhy` / `PRC_mzddld` / `PRC_zheng_feng_yun_dong` 的完成状态。
- 32 项是**独立开启门槛**：不分配成员，不进 `search_filters`，不挂自动锁定；`PRC_TS_auto_1..7` 中也没有它们。
  - 其中 `PRC_jzdh`、`PRC_cpc_six_conference`、`PRC_quan_mian_kang_zhan`、`PRC_shi_shi_nan_liao` 原树是 `always = no`，由原 mod 的 `PRC_zhuxian.13/.23/.102` 等事件完成；兼容层不改这些事件。
  - 其余前置保持原树的正常完成方式。

### 3.2 核心圈国策簇

- 新增根国策 `PRC_TS_circle_root`，位置 `(58,8)`，`available = { always = no }`，由 daily 自动完成。
- 7 名成员的任命国策以根国策为前置；七列 x=52/54/56/58/60/62/64，依次为周恩来、刘伯承、朱德、彭德怀、刘少奇、邓小平、陈云；y=10 任命，y=11/12/13 第 1/2/3 个专属国策。
- 21 个专属国策 `cost=10`，按成员特色命名；`available` 为动态 `custom_override_tooltip`（始终 `always = no`），点击/悬停显示状态、剩余天数与效果：
  - `PRC_TS_stage_timer_1..7` 在 daily 中倒数 70 天，但**只有上一阶段普通链全部完成后才开始递减**：`PRC_TS_stage1_norm_done_1..7` 门控第 2 个专属，`PRC_TS_stage2_norm_done_1..7` 门控第 3 个专属。
  - 严格串行：任命 → 70 天 → 第 1 个专属 → **第 1 段普通链全部完成** → 70 天 → 第 2 个专属 → **第 2 段普通链全部完成** → 70 天 → 第 3 个专属。**不再要求 `PRC_TS_stage_unlocked_*`（已移除），阶段进度与任务完成解绑**；
  - 任命时重置 70 天计时；任免/旧存档兜底在 `PRC_TS_init`、`PRC_TS_do_assign_*`、`PRC_TS_do_remove_*` 和 daily 顶部。
  - **每日钩子必须用 tag 专用 action**：`on_daily` 在 HOI4 中对每个国家各执行一次，旧写法在其内部 `every_country` 过滤 PRC 导致 `PRC_TS_daily` 每天被调用“国家数”次、35/70 天计数瞬间耗尽。本版改为 `on_daily_PRC` / `on_daily_GER`（以及 `on_monthly_GER`），每日只调用一次。
  - 顺带修复日志中的错误：`PRC_TS_finish_4 = yes` 曾写在 `limit` 块内（Invalid trigger）；5 处作战决议误用了 `political_power >`，已改为 `has_political_power >`。
  - **点击/悬停提示**：`available` 改变为按状态分支的 `custom_override_tooltip`：未任命 / 未轮到（前一个专属未完成）/ 等待上一段普通链 / 倒计时 / 已完成。倒计时绑 `DAYS = [?PRC_TS_stage_timer_<N>]`，由 `PRC_TS_stage_countdown_1_tt` 等 3 个 key 输出“剩余 X/70 天”与阶段效果；另有 completed / not_assigned / wait_prev / wait_norm 4 个 key。
  - **高亮效果（仿超级苏联）**：daily 末尾调用 `PRC_TS_update_shine`。只有正在 70 天倒计时的专属国策 `activate_shine_on_focus`，其余自动 `deactivate_shine_on_focus`；此效果纯视觉，不改变可用性。
  - **普通国策进行中提示**：daily 末尾按顺序运行 `PRC_TS_find_normal_target_1..7`，它们复制 `PRC_TS_auto_i` 的完整条件链，把命中分支的 `complete_national_focus` 换成 `set_variable = { PRC_TS_normal_target_i = <全局目标序号> }`，并剔除副本中的事件/flag 副作用（真正完成仍由 `PRC_TS_auto_i` 在 35 天到期时执行）。160 个自动目标的 `available` 顶部加入当前目标分支：对应成员 `PRC_TS_normal_target_i` 等于该目标序号时，用 `PRC_TS_normal_countdown_tt` 显示“剩余 X/35 天”。`PRC_TS_update_normal_shine` 只给当前目标 `activate_shine_on_focus`，其余用 `deactivate_shine_on_focus` 熄灭；存档/读档后由 daily 重算，旧存档无该变量时自动补 0。
- 专属国策完成后：给对应成员升级核心圈精神，并把 `PRC_TS_timer_<N>` 重置为 35 天。
  - 精神定义：`common/ideas/PRC_TS_circle_ideas.txt`，`BH3_TS_PRC_circle_<成员>_1..3` 共 21 个；第 1 个 `add_ideas`，第 2/3 个用 `swap_ideas` 换代。
  - 第 3 个专属国策额外 `add_ideas = BH3_TS_PRC_legacy_<成员>`（7 个专长精神），只提供特色加成，不再解锁国策链。
  - 图标：`interface/PRC_TS_core.gfx` 新增 21 个 `GFX_PRC_ICF_*` sprite（纹理来自 3672464695）。
- 7 名成员的自动链现为 **160** 个去重目标（162 次调用，2 个跨成员共享节点）：第四轮在 f9a0ef5 的 109 项上移除周恩来政治线 13 项，补入 64 项漏项，共 109-13+64=160。3 条军队路线保留 `search_filters` 与 `PRC_TS_auto_2` 自动锁定，由 `PRC_TS.2` 选线事件完成，不计入自动目标。第 1 段从第 1 个专属国策完成后开始；旧阶段 2、3 已合并为第 2 段。基础链见设计稿 §5.2，两组后期国策见 §5.3–5.4，决议门控见 §5.7。
- 已任命成员的自动链在国策树中锁定，不能手动点；可通过“免除核心圈”决议解除任命。

### 3.3 互斥路线与任务判定

- 三路线最终国策的全部前置共 8 项：`PRC_ji_xie_hua_gai_zhuang`、`PRC_zztkscyf`（装甲），`PRC_xdhbbbd` → `PRC_wssszzs`、`PRC_hchbbjs`（步兵），`PRC_xdhpbbd` → `PRC_cpc_army_pbxx`、`PRC_huo_pao_xian_dai_hua`（炮兵）。刘伯承链完成装甲两项后等待；朱德链在 stage2 先补炮兵/步兵四项，八项齐备后才触发 `PRC_TS.2`（不再在刘伯承第 2 段末尾提前弹事件）。选线只完成所选路线，另两条互斥路线不补齐；三条路线仍保留 `search_filters` 与 `PRC_TS_auto_2` 自动锁定。`PRC_xdhrmgmjd` 按原版单个 prerequisite 块的 OR 语义在选线后由朱德链立即完成（先于战时组）；未选路线不触发。
- 刘少奇土地路线 `PRC_TS.1`、教育路线 `PRC_TS.3`；
- 任务 2“整风”：`PRC_TS_task_2` 在完成“星火”后可见、须玩家先点击启动；`PRC_TS_daily` 在 `PRC_TS_active_task = 2` 且 `has_completed_focus = PRC_zheng_feng_yun_dong` 时结束任务。第四轮起，`PRC_mzddld`→`PRC_dlswtdrgjy` 的 13 个右上政治线国策已从周恩来自动链释放、改回玩家手动，`PRC_TS_auto_1` 内旧 `PRC_TS_active_task = 2` 日期门控已删除；原 1940/1941.6.1 时间门槛、`PRC_TS_fail_3` 与 90 天重试仍保持移除。**另已移除整风路径上 4 个原版日期门控**：`PRC_sjlymdl` 1937.8.1、`PRC_lcjgmdz` 1938.6.1、`PRC_gzwmdxx` 1939.9.1、`PRC_zdddzf` 1940.1.1；现在满足国策前置即可推进该线。
- **事件类进度统一为次日触发（第九轮；取代第八轮土改专用的 `PRC_TS_try_land_event`）**：daily 末尾 `PRC_TS_try_route_events` 检查三个脚本化触发器 `PRC_TS_event_land_ready` / `PRC_TS_event_edu_ready` / `PRC_TS_event_army_ready`。条件满足当天只设 `PRC_TS_{land,edu,army}_event_pending`；下一次 daily 仍满足才清 pending、设对应 `_event_fired` 并触发 `PRC_TS.1/.3/.2`（条件失效则清 pending）。`PRC_TS_auto_3`/`auto_5` 内原先直接 `set_country_flag`+`country_event` 的事件分支已改为空等待分支（land：`NOT land_event_fired` 等；edu：`NOT route_edu_*`；army：八项齐全且无路线最终 focus 完成），35 天计时不再触发事件。
- **事件完成后立即推进下一项**：`PRC_TS.1`/`.3`/`.2` 的 7 个选项在设置路线 flag 并完成该路线首个国策后，立即调用 `PRC_TS_auto_5`（`.1/.3`）或 `PRC_TS_auto_3`（`.2`）再完成下一项普通国策，并把该成员 `PRC_TS_timer_*` 重置为 35 天；随后调用对应 `PRC_TS_find_normal_target_*` 与 `PRC_TS_update_normal_shine` 刷新当前目标提示。
- **路线门控**：`PRC_kzsmyd` / `PRC_jflkdz`（auto5 + finder5 各 2 条）仍要求 land 路线 flag；`PRC_TS_auto_3` / finder3 的“八项齐全”分支改为等待“尚未完成任一 army 路线最终 focus”，防止未选线时推进 `PRC_xdhrmgmjd` 或战时组。
- 任务 3“经营”：`PRC_TS_task_3` 的 `available` 要 `num_of_civilian_factories > 249`；`PRC_TS_daily` 在 `PRC_TS_active_task = 3` 且 `OR = { has_country_flag = PRC_four_year_plan_completed; num_of_military_factories > 400 }` 时结束任务（第十轮：由“且”改为“或”）。
- `PRC_zyzzjkdhy` / `PRC_zheng_feng_yun_dong` 仍分别作为任务 1 / 2 的完成目标；原任务 2 的 `PRC_mzddld` 不再作为任务目标。
- 工业链：`PRC_pqslgcs`、`PRC_pxjsgr` 纳入邓小平自动链（并加筛选/锁定）；`PRC_wcgyhgz` 自动完成要求 `PRC_four_year_plan_completed`；`PRC_ggxmzzyjj` 与 `PRC_beizhanbeihuang` 等待 `PRC_wcgyhgz`，避免提前完成触发原版四年计划的 `cancel_trigger`。原版四年计划第 3 阶段还需陈云第 2 段的 `PRC_gfjswyh`，第 4 阶段需 `PRC_xbjxzzc`、`PRC_gong_ye_xian_dai_hua`；自动推进“经营”需邓小平、陈云均被任命。
- “决战”在任务 2“整风”完成（`PRC_TS_done_2 = 1`）、`date > 1941.6.1` 且对 CHI 交战时自动开始，**不以任务 3“经营”为前置**（四年计划在内战期间会被锁定，避免错过战争窗口）；若此时 `PRC_TS_active_task = 3`（经营进行中），允许切换为任务 4，`done_3` 保持 0，战后再启动；任务 5 的自动开始同样允许从 active_task 3 抢占；90 天坚守计数和策反地方部队条件都使用 `PRC_TS_holds_3_key_states`。
- **决战可见化（第十轮）**：此前任务 4/5 没有任务决议，自动把 `PRC_TS_active_task` 切到 4 后玩家界面没有任何“决战”条目，只有 90 天完成后的策反决议，表现为“自动解锁没实现”。新增 `PRC_TS_task_4` 决议（整风完成后可见）：满足 `date > 1941.6.1`、`has_war_with = CHI` 且 `OR = { PRC_TS_idle; active_task = 3 }` 时可点击，`complete_effect = PRC_TS_start_4`；`PRC_TS_daily` 的原自动启动保留（抢占经营同样保留）。开战后的 daily 自动切 4，或玩家点击该决议，均会进入任务 4。
- **经营奖励补发（第十一轮）**：`PRC_TS_jingying_complete_ready = OR { has_country_flag = PRC_four_year_plan_completed; num_of_military_factories > 400 }`。`PRC_TS_start_4` 开头与 daily 的 `active_task = 4` 分支都检查：`done_3 = 0` 且 ready → `PRC_TS_grant_task3_reward`（done3=1、`BH3_TS_PRC_jingying_blessing`、`PRC_TS_slots = 7`）；`PRC_TS_finish_3` 改为调用同一 helper，daily 任务 3 条件改用该 trigger。补发同时覆盖手动点击任务 4、自动抢占经营，以及已 `active_task=4` 的旧存档。
- **速胜完成决战（第十一轮）**：`PRC_TS_civil_war_won = OR { CHI has_capitulated; has_global_flag = IAR_China_cpc_win }`。活动任务 4 中，`hold_days > 89` 仍走 `PRC_TS_finish_4`（原奖励）；否则若 `PRC_TS_civil_war_won`，走 `PRC_TS_finish_4_fast`：done4=1、清 defense_phase，**不发**已无用的策反解锁/旧祝福，改 `add_timed_idea = { idea = BH3_TS_PRC_juezhan_victory_blessing days = 180 }`（政治点获取 +20%、稳定度 +10%）。新增 idea 与中英 name/tt 2 条。另将 `PRC_TS_war_group_active` 的 `IAR_China_cpc_win` 判断改为 global flag（原版由 `PRC_zhuxian.71` `set_global_flag` 设置），并保留 country flag OR 兼容。

### 3.4 东方红后续组（14 项）

- 完成 `PRC_dfh_tys` 后，原版 `PRC_zhuxian.38` 完成根 `PRC_communist_ideal`；其后 13 项分别接在周恩来（含根共 8 项）、刘少奇（4 项）、邓小平（2 项）的基础第 2 段之后。第四轮补齐刘少奇/邓小平的 DFH 原树前置链（刘少奇 18 项、邓小平 `PRC_da_sheng_chan_yun_dong` 等），否则 `PRC_dfh_tys` 实际无法点出。
- 周恩来链进入第 2 段后（不再要求 `PRC_dlswtdrgjy`）先检查 `PRC_dfh_tys`，再兜底完成 `PRC_communist_ideal`，随后 `PRC_rmgmzzc` → `PRC_wlsyrez` / `PRC_wlsybypdrez` → `PRC_jgmjxdd` → `PRC_xzzdsl` / `PRC_xqgdjf` → `PRC_mao_ze_dong_si_xiang`。原版互斥的两项 `PRC_wlsyrez` / `PRC_wlsybypdrez` 依次完成（参考 380 自动聚焦顺序）。
- 刘少奇：`PRC_jie_ji_dou_zheng` → `PRC_jun_min_tuan_jie` → `PRC_wlgczyfdzs` → `PRC_li_shu_hua_kai`；需等 `PRC_ggxmzzyjj`（邓小平）、`PRC_mao_ze_dong_si_xiang` 及 `PRC_wlsyrez` / `PRC_wlsybypdrez` 完成。
- 邓小平：现有 `PRC_ggxmzzyjj` 改为受 `PRC_communist_ideal` 门控，随后 `PRC_beizhanbeihuang`。这些节点均加了 `PRC_TS_auto_1/5/6` 锁定和对应 `search_filters`。

### 3.5 战时组（22 项）

- `PRC_zhuxian.72`（内战开始）自动完成根 `PRC_guo_gong_nei_zhan`；根下的 21 项接在基础第 2 段之后：彭德怀 6 项（人民战争分支）、刘伯承 7 项（存人失地/战略相持）、朱德 8 项（战略进攻 + 解放全中国）。
- 新增脚本触发器 `PRC_TS_war_group_active`（`has_war_with = CHI` 且未持 `IAR_China_cpc_win`）；战时自动链的所有新步骤都要求它，战后暂停。
- `PRC_ren_min_zi_di_bing` 等 `PRC_jfzz_2`；`PRC_fqjsgs` 等 `PRC_jfzz_3`；`PRC_jie_fang_quan_zhong_guo` 等五个跨线前提全部完成才执行。
- 陈云未新增该组；`PRC_cpc_new_china` 等战后节点不在本组。21 个新目标均加 `PRC_TS_auto_2/3/4` 锁定和对应筛选器。
- 第四轮：彭德怀理论前置 `PRC_jjfwjjy`→`PRC_ghzsll`→`PRC_lyjcwl`。朱德链 stage2 先补 `PRC_cpc_army_pbxx`→`PRC_huo_pao_xian_dai_hua`→`PRC_wssszzs`→`PRC_hchbbjs` 四路线前置，待八项齐备触发 `PRC_TS.2` 并完成 `PRC_xdhrmgmjd`；之后进入战时组（优先），再补其余 12 项军事国策。刘少奇补全的 DFH 前置同样使用 `complete_national_focus`，因此会同时完成 `PRC_shzyhqx`/`PRC_xsdzgrm` 等原版互斥分支。

### 3.6 土地改革首次取消与顾问效果

- `PRC_TS_auto_5` 的 `PRC_TS.1` 路线事件前加门控：必须已有 `PRC_Engage_deeply_people_lives_complete` 且无 `PRC_minzumaodun`。这等待原版 `PRC_zhuxian.41` 后出现的 5 个民族政策决议（`PRC_Engage_deeply_people_lives` → ... → `PRC_Respect_freedom_belief`，各 7 天）走完，避免绕过“第一次点土改路线会被取消”。（该段现属刘少奇第 2 段。）
- 10 个自动链国策的顾问条件奖励统一为强分支：`PRC_wangguanlan_flag`（`PRC_msdztd`、`PRC_pjfptd`、`PRC_whtdzc`、`PRC_jian_zu_jian_xi`）、`PRC_gaogang_flag`（`PRC_gszgyj`、`PRC_xbjxzzc`）、`PRC_pengzhen_flag`（`PRC_lao_dong_yu_zhi_shi`）、`PRC_wangjiaxiang_flag`（`PRC_shzywhjy`）、`PRC_lifuchun_flag`（`PRC_xi_bei_tie_lu_jv`）、`PRC_zhangwentian_flag`（`PRC_pyjsrc`）。在 `completion_reward` 中把该 flag 条件改成 `always = yes`。`PRC_dlswtdrgjy` 的毛泽东领袖条件未改。

### 3.7 远征（第十二轮）

- **去重原版途径**：删除 `PRC_TS_reclaim_taiwan`、`PRC_TS_join_anti_fascist` 两个重复决议及 `PRC_TS_taiwan_unlocked` / `PRC_TS_anti_fascist_unlocked` / `PRC_TS_anti_fascist_joined` / `PRC_TS_taiwan_recovered` 全部引用。台湾使用原版 `PRC_Claiming_against_Japan_taiwan` → `PRC_zhuxian.69/70`；反法西斯战争使用原版 `PRC_fang_yan_shi_jie` → `PRC_ytzbjzz`（`PRC_zhuxian.94`）→ `PRC_sjrmdffxsdz`。
- **任务 5 完成判定**：`PRC_TS_air_tier > 7`、`PRC_TS_navy_tier > 7`、`controls_state = 524 / 1114`，且 `OR { has_completed_focus = PRC_ytzbjzz; has_completed_focus = PRC_sjrmdffxsdz; has_war_with = GER; has_war_with = ITA }`。`PRC_TS_start_5` 不再设置台湾/反法西斯 unlock flag。
- **空军数值重做**：`BH3_TS_PRC_air_1..8` 改为按 1941.7 德/英/美/意/苏五国空军的精神数值为参考的 8 阶段累计表（8 个 `add_ideas` 仍叠加）。最终总值：对空探测 +20%、最大速度 +15%、航程 +20%、训练经验 +30%、王牌 +30%、事故 -25%、任务经验 +20%、对空攻击 +30%、防御 +30%、机动 +25%、任务效率 +20%、制空权任务效率 +20%、制空权 +10%、密接支援效率 +25%、地面支援 +25%、对地攻击 +15%、对海任务效率 +15%、对海轰炸 +15%、对海瞄准 +15%、对地轰炸瞄准 +10%、战略轰炸 +20%、受损经验 -20%、夜间/恶劣天气惩罚 -20%。8 阶段数值表与对照见设计稿 §5。
- **专属设计团队（MIO，4；第十二轮修订）**：删除原 `common/ideas/PRC_TS_air_navy_designers.txt` 的 4 个 legacy `designer=yes` idea；新增 `common/military_industrial_organization/organizations/PRC_TS_air_navy_organizations.txt`，4 个新增 MIO（不修改也不解锁原 PRC 沈阳/哈尔滨/大连/船舶工业局等 MIO）：`PRC_TS_air_designer_1_organization` → `IAR_plane_1_organiztion`（人民航空工业局，战斗机/舰载战斗机，梅塞施密特式德国模板）；`PRC_TS_air_designer_2_organization` → `IAR_cas_1_organiztion`（东北航空制造厂，近距支援/海航轰炸，容克斯式德国模板）；`PRC_TS_navy_designer_1_organization` → `IAR_capital_1_organiztion`（人民海军江南造船所，主力舰/航母，德意志造船厂式德国模板）；`PRC_TS_navy_designer_2_organization` → `IAR_screen_1_organiztion`（人民海军大连造船厂，屏卫舰，日耳曼尼亚造船厂式德国模板）。4 个均 `include` 德国式 rebalance 后的 IAR 模板（继承其 initial trait、trait 树、装备/生产线加成，均衡作战收益 + 产能/效率加成；不采用美国式高数值+高造价模板），仅 `allowed = { tag = PRC }`、`available = { PRC = { has_country_flag = <对应阶段 flag>_unlocked } }`；flag 仍由 air/navy finish 1–6 发放。
- **专属军种顾问 / 总司令（8）**：新增 `common/characters/PRC_TS_air_navy_characters.txt`；`air_chief` 2（王弼 `air_chief_reform_2`、刘善本 `air_chief_safety_2`），`navy_chief` 2（张爱萍 `navy_chief_maneuver_2`、林遵 `navy_chief_decisive_battle_2`），`high_command` 4（徐深吉 air/`air_air_superiority_2`、聂凤智 air/`air_close_air_support_2`、邓兆祥 navy/`navy_amphibious_assault_2`、方强 navy/`navy_fleet_logistics_2`）；全部由 `has_country_flag` 控制 visible/available，并只允许 original_tag PRC。
- **解锁映射**：空军阶段 1→制造商1、2→军种顾问1、3→总司令1、4→制造商2、5→军种顾问2、6→总司令2；海军同构（1→制造商1、2→军种顾问1、3→总司令1、4→制造商2 + 超级舰船科技、5→军种顾问2、6→总司令2）。12 个解锁 flag 在对应的 `PRC_TS_air_finish_N` / `PRC_TS_navy_finish_N` 中 `set_country_flag`；阶段 7–8 只升级空军/海军精神。
- 中英文各新增 4 个设计团队 name+desc（8 条）与 8 个顾问 name（8 条），并删除原台湾/反法西斯 4 条；307 个 key（295−4+16），集合一致。
## 四、德国实现摘要

- **铁血**：完成四年计划后开启；条件为 `GER_rearm_progress >= 40`、`GER_debt_burden <= 30`、陆军师 >= 80、军用工厂 >= 40；奖励债务重组、财政储备、重整进度和军备动员阶段晋级，刷新工业分类。
- **闪电**：365 天内 POL 与 FRA 投降；总动员 `days_remove` +365，未激活则在启动时补。
- **公海**：完成“铁血”+ `GER_Z_plan`；拥有超级战列舰科技和至少 1 艘航母；解锁 `BH3_TS_GER_Z_carrier_deck_tech` 并启用特殊航母甲板。
- **东方**：完成“闪电”+ 对苏交战 + 未选“同盟”；控制 206/193/209 或苏联投降；奖励常驻动员人民精神和 `GER_War_mobilization_level` +15。
- **同盟**：完成“公海”+ 对英交战 + 未对苏交战 + 未完成 `GER_bbls`；奖励总动员永续和到期惩罚抵消，并暂停历史线自动对苏宣战。
- 详细条件与数值见德国设计文档。

## 五、兼容覆盖与文件清单

兼容覆盖（锁定 帝国雄心 1.7.3）：
- `events/GER_Reich_rises_again.txt`：`GER_bbls` 分支加入 `BH3_TS_GER_pause_barbarossa` 条件。
- `common/decisions/ai_chi.txt`：`AI_CHI_united_front` 加入 `BH3_TS_pause_chi_sov` 条件。
- `common/national_focus/prc.txt`：帝国雄心 PRC 国策树副本 + 核心圈/成员链改动。原 mod 更新后需重新同步。

PRC 文件：
- `common/national_focus/prc.txt`
- `common/decisions/PRC_TS_challenges.txt`、`common/decisions/PRC_TS_westward_decisions.txt`、`common/decisions/categories/PRC_TS_categories.txt`
- `common/scripted_effects/PRC_TS_effects.txt`、`common/scripted_triggers/PRC_TS_triggers.txt`
- `common/on_actions/BH3_TS_on_actions.txt`、`events/PRC_TS_events.txt`
- `common/ideas/PRC_TS_blessings.txt`、`common/ideas/PRC_TS_circle_ideas.txt`、`common/military_industrial_organization/organizations/PRC_TS_air_navy_organizations.txt`
- `common/characters/PRC_TS_air_navy_characters.txt`
- `common/technologies/PRC_TS_naval_super.txt`、`common/units/equipment/modules/PRC_TS_super_ships.txt`
- `interface/PRC_TS_core.gfx`
- `localisation/simp_chinese/PRC_TS_l_simp_chinese.yml`、`localisation/english/PRC_TS_l_english.yml`

德国文件：
- 决策：`BH3_TS_germany_challenges.txt`、`categories/BH3_TS_categories.txt`
- 效果/触发器：`BH3_TS_effects.txt`、`BH3_TS_triggers.txt`、`BH3_TS_on_actions.txt`
- 事件/精神/科技：`BH3_TS_events.txt`、`BH3_TS_blessings.txt`、`BH3_TS_naval.txt`、`BH3_TS_carrier_modules.txt`
- 本地化：`BH3_TS_l_simp_chinese.yml`、`BH3_TS_l_english.yml`

## 六、校验记录

2026-12-19 静态检查通过：
- 括号平衡：`PRC_TS_effects.txt`、`prc.txt`、`PRC_TS_circle_ideas.txt`、`PRC_TS_core.gfx`；
- `prc.txt` 共 253 个 focus、ID 唯一、绝对坐标无碰撞；29 个 `PRC_TS_` 核心圈国策；
- 32 项开启前置在 `PRC_TS_auto_*` / `search_filters` / 自动锁定中均为 0；7 条自动链的 **160** 个去重目标（162 次调用）归属与筛选器/锁定一致；筛选器并集 **200**（自动 160 + 核心圈专属 28 + 5 个西部战略门控 + 4 个原事件门控 + 3 条军队路线），不含 32 项开启前置；
- 新组 36 项中，`PRC_communist_ideal` 仍纳入周恩来链兜底，`PRC_guo_gong_nei_zhan` 由事件完成、不进自动链，其余 34 项仍在自动链中；`PRC_TS_war_group_active` 被 21 个战时新步骤引用；
- 10 个顾问条件已统一为强分支；`PRC_TS.1` 已加原版土改事件门槛；
- 21 个核心圈精神 + 7 个专长精神定义、引用、中英文 key 齐全；30 个核心圈 sprite 均有定义且纹理存在；
- 中英文 localisation 各 307 个 key（不含文件语言头行；第四轮新增 12 个 westward 决议 key，第六轮新增 7 个专属国策状态/倒计时 key，第七轮新增 1 个普通国策倒计时 key，第十轮新增 2 个决战任务 key，第十一轮新增 1 个速胜祝福 key；第十二轮删 4 个旧台湾/反法西斯决议 key、增 16 个制造商/顾问 key），集合一致；新增决议 5 个、分类 1 个的 key 均存在。
- 第四轮：移除 13 项周政治线和 `PRC_chi_jiu_kang_zhan` 的过滤/锁定；79 个漏项中 73 个新增过滤（79 项内余下 4 个手动根 + 2 个不可达子节点；另 `PRC_chi_jiu_kang_zhan` 原已筛选、一并移除），其中 64 个新增自动目标；5 个门控决议存在且只引用合法 focus。
- 第五轮：`on_actions/BH3_TS_on_actions.txt` 已改为 `on_daily_PRC` / `on_daily_GER` / `on_monthly_GER`（无裸 `on_daily`，否则每国各执行一次会导致 35/70 天计时被耗尽）；`PRC_TS_stage1_norm_done_1..7` / `PRC_TS_stage2_norm_done_1..7` 各 7 个定义、各 7 个引用；阶段 2/3 计时分支已挂对应 `..._norm_done_N = yes`；`PRC_TS_finish_4` 已从 `limit` 内移出；`PRC_TS_challenges.txt` 5 处 `political_power >` 已改 `has_political_power >`；括号平衡、自动目标 160/162 与筛选器 200 复算一致。
- 第六轮：21 个专属国策的 `available` 改为动态 `custom_override_tooltip`（7 个中英 key，倒计时用 `[?PRC_TS_stage_timer_N]`）；`PRC_TS_update_shine` 只在当前倒计时专属国策上 `activate_shine_on_focus`。移除 `PRC_sjlymdl`/`PRC_lcjgmdz`/`PRC_gzwmdxx`/`PRC_zdddzf` 的 4 条 `date >` 限制；`prc.txt` 中不再存在 `date > 19xx`；中英 key 各 290、集合一致。
- 第七轮：`PRC_TS_find_normal_target_1..7` 定义/调用各 7、`PRC_TS_update_normal_shine` 每日调用；160 个自动目标均已包入普通国策倒计时 `available` 分支，共 162 条（2 个共享节点各 2 条）；`PRC_TS_normal_countdown_tt` 中英齐全；finders 的 `set_variable` 共 169（162 个目标赋值 + 7 个清零）且不含事件/flag 副作用；中英 key 各 291。
- 第八轮（存档确认）：`PRC_TS_timer_5=1700`（剩 17 天）、`PRC_TS_stage_timer_5=7000`、stage2 已完成、`PRC_Engage...complete=1`、`PRC_minzumaodun=0`、`land_event_fired=0`，证明旧逻辑需等 stage2 完成后的 35 天计时。
- 第九轮：`PRC_TS_try_route_events` 定义/调用各 1；`PRC_TS_event_{land,edu,army}_ready` 各 1 定义 2 引用；effect 文件中只余 `PRC_TS_try_route_events` 的 3 条 `country_event`（auto 链中的触发已移除）；`events/PRC_TS_events.txt` 7 个选项均有 `PRC_TS_auto_* = yes`、`PRC_TS_timer_* = 35`、finder 与 shine 刷新各 1 次；三个 `*_event_pending` 均有挂起/次日触发/清 pending 路径；括号平衡，自动目标 160 / 筛选器 200 / key 291 不变。
- 第十轮：`PRC_TS_task_3` 完成条件已用 `OR = { has_country_flag = PRC_four_year_plan_completed; num_of_military_factories > 400 }`；新增 `PRC_TS_task_4` 决策（`visible` 需 done2=1 done4=0，`available` 需 1941.6 后对 CHI 交战且 idle 或 active_task=3）；3 处 `PRC_TS_task_3_desc`/`PRC_TS_task_4*` 本地化齐全，中英 key 各 293（291+2）；括号平衡、自动目标 160 与筛选器 200 不变。
- 第十一轮：`PRC_TS_jingying_complete_ready` 1 定义 3 引用（daily 任务3 / start4 / active4 补发）；`PRC_TS_civil_war_won` 1 定义 1 引用；`PRC_TS_grant_task3_reward` 1 定义 3 引用；`PRC_TS_finish_4_fast` 1 定义 1 引用；`BH3_TS_PRC_juezhan_victory_blessing` idea 已定义且 `add_timed_idea days=180`，中英 name/tt 齐全；`PRC_TS_war_group_active` 的 IAR_China_cpc_win 改查 global flag；中英 key 各 295；括号平衡。
- 第十二轮：删除 2 个重复决议（`PRC_TS_reclaim_taiwan` / `PRC_TS_join_anti_fascist`）及 4 个旧解锁/追踪 flag 引用；`PRC_TS_finish_5` 的 `OR` 已接原版 `PRC_ytzbjzz` / `PRC_sjrmdffxsdz` / GER-ITA 交战，台湾仍以 `controls_state = 524 / 1114` 判定；`BH3_TS_PRC_air_1..8` 24 个不同修正项加总核对（对空攻击 0.30 / 防御 0.30 / 机动 0.25 等）；新增 4 个 MIO 设计团队（`PRC_TS_{air,navy}_designer_{1,2}_organization` 分别 include 德国式 `IAR_plane_1_organiztion` / `IAR_cas_1_organiztion` / `IAR_capital_1_organiztion` / `IAR_screen_1_organiztion`；allowed tag PRC、available 由既有 4 个 designer unlock flag 控制；旧 legacy designer idea 文件已删）；新增 8 个 character advisors（air_chief 2、navy_chief 2、high_command 4，含 2 个 ledger=air 与 2 个 ledger=navy），全部 flag 解锁；12 个 `*_unlocked` flag 在 air/navy finish 1–6 设置；中英 307 key 集合一致；括号平衡，自动目标 160 / 筛选器 200 未动。

尚未进行游戏内实机验证；实机清单见进度看板。

## 七、已知限制与未实现项

- 德国：每日检查最多延迟一天；同盟路线“美国退出战争”的实现依赖和平会议/战争结果；特殊航母甲板需改装旧航母或新建；其余 6 国任务未实现；
- PRC：独立 `PRC_TS_defection` 分类、核心圈 inlay/倒计时 UI、海空建筑前置、远征军派遣校验尚未实现；
- 自动链使用 `complete_national_focus` 绕过前置/可用性；部分链外前置依赖旧设计假设，需实机确认；
- 兼容覆盖文件锁定 帝国雄心 1.7.3，原 mod 更新后需重新同步。

## 八、变更记录

- **2026-12-19**：把 32 项核心圈开启前置从成员链、筛选器和自动锁定中剥离；整理进度、设计与实现文档。
- **2026-12-19（追加）**：纳入东方红后续组 14 项与战时组 22 项；保留土改首次取消门槛；10 个顾问分支统一取强效果。
- **2026-12-19（第三轮）**：前三个任务奖励统一为核心圈槽位；任务 2/3 改名为“整风”/“经营”，任务 2 完成整风运动，任务 3 需 250 民用工厂、四年重工业计划及 400 军用工厂；三段式自动链并为两段，第 3 专属国策改为成员特色专长；工业链补入 `PRC_pqslgcs` / `PRC_pxjsgr` 并以四年计划完成门控 `PRC_wcgyhgz`。
- **2026-12-19（第四轮）**：补齐 32 前置外 79 个漏项中的 73 个；周恩来 13 项政治线释放给玩家、改接情报/外交/扩张；新 `PRC_TS_westward_group` 五决议门控；`PRC_xdhrmgmjd` 改为三路线任一完成（原版 OR）；未选路线不补齐；自动目标 160、筛选器并集 200。
- **2026-12-19（第五轮）**：修复 `on_daily` 每国执行导致计时加速；改为 `on_daily_PRC` / `on_daily_GER` / `on_monthly_GER`；阶段顺序严格串行为 1 专属→1 普通→2 专属→2 普通→3 专属；修复 `PRC_TS_finish_4`、5 处 `political_power` 日志报错。
- **2026-12-19（第六轮）**：仿超级苏联给 21 个专属国策加入点击/悬停状态与剩余天数提示，并给当前倒计时专属国策加 shine 高亮；移除整风路径 4 个原版日期门槛，整风可提前推进。
- **2026-12-19（第七轮）**：同样给正在进行的普通国策加剩余天数提示与 shine：新增只读的 `PRC_TS_find_normal_target_1..7` 预选当前目标，160 个自动目标 `available` 显示 `剩余 X/35 天`；`PRC_TS_update_normal_shine` 维护普通国策高亮。
- **2026-12-19（第八轮）**：修复刘少奇土改事件延迟触发；并给 `PRC_kzsmyd`/`PRC_jflkdz` 补土地路线 flag 门控。
- **2026-12-19（第九轮）**：三个路线事件统一次日触发（daily `PRC_TS_try_route_events` + pending flag），35 天计时不再限制事件；事件选项完成后立即自动推进下一项普通国策并重置 35 天计时、刷新目标与 shine。
- **2026-12-19（第十轮）**：任务 3“经营”完成条件改为“`PRC_four_year_plan_completed` 或军用工厂 >400”；任务 4 新增 `PRC_TS_task_4` 可见任务决议（开战后可手动点击 `PRC_TS_start_4`，也可抢占经营），保留 daily 自动启动，解决“决战自动解锁不可见”的问题。
- **2026-12-19（第十一轮）**：任务 4 开始时若经营已完成条件则补发 7 槽与经营祝福（含旧存档 active_task=4 的每日补发）；90 天内击溃 CHI/取得全国胜利也算完成决战，速胜分支改发 180 天 +20% 政治点获取/ +10% 稳定度的限时精神；修正 war_group_active 的胜利 flag 为 global。
- **2026-12-19（第十二轮）**：远征收尾——删除自建的台湾/反法西斯重复决议，改接原版路线；按五国 1941.7 空军加成重做 8 阶段 PRC 空军数值（累计 24 项）；新增各 2 个空军/海军专属制造商、2 个军种顾问、2 个总司令（共 12 项阶段奖励）。
- **2026-12-14**：按截图重排 32 项开启前置；核心圈七列排版、21 个 70 天自动专属国策（当时为三阶段）与核心圈精神；修复免除任命、军队路线事件等断点（整风重试已在第三轮移除）。
- **2026-12-12**：德国 5 任务、PRC 5 任务与核心圈首版。
