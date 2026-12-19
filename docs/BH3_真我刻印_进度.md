# 【真我】刻印 · 进度看板

最后更新：2026-12-19
对象：`compat/BH3_TrueSelf`（BH3 真我刻印兼容层）

- 设计规则：[BH3_真我刻印_PRC任务设计.md](BH3_真我刻印_PRC任务设计.md)（PRC）、[BH3_真我刻印_德国任务设计.md](BH3_真我刻印_德国任务设计.md)（德国）
- 技术实现：[BH3_真我刻印_实现记录.md](BH3_真我刻印_实现记录.md)

## 当前状态

代码已落地，2026-12-19 第十二轮静态校验通过；**尚未完成游戏内实机验证**。当前没有已知的阻断性代码问题，下一步以实机回归为主。

| 模块 | 实现 | 验证 | 备注 |
|---|---|---|---|
| 德国 5 个任务 | 已实现 | 待实机 | 铁血 / 闪电 / 公海 / 东方 / 同盟 |
| PRC 5 个任务 | 已实现（2026-12-19 重做） | 静态校验通过；待实机 | 星火 / 整风 / 经营 / 决战 / 远征 |
| PRC 核心圈 | 已实现（2026-12-19 重做） | 静态校验通过；待实机 | 任务奖励=槽位；两段式链 + 第 3 专属国策特色专长 |
| PRC 互斥路线事件 | 已实现 | 待实机 | 土地 / 军队 / 教育 |
| PRC “远征”海空建设 | 已实现核心链（第十二轮重做） | 待实机 | 海空各 8 段（空军 24 项累计数值）+ 原版台湾/反法西斯 + 各 2 制造商/军种顾问/总司令 |
| 独立 `PRC_TS_defection` 分类 | 未实现 | — | 目前三档策反与任务决议同组 |
| 核心圈 inlay 面板 / 倒计时显示 | 未实现 | — | 目前只有国策树节点与文本说明 |
| 海空建筑前置、远征派遣校验 | 未实现 | — | 设计目标，未接入脚本 |

## 2026-12-19 第一轮：32 项开启前置剥离（历史记录）

1. **32 项核心圈开启前置已从成员链中剥离。** 它们是开启核心圈的最少前置（`PRC_TS_core_circle_prereqs` / `PRC_TS_core_circle_minimum`，定义在 `PRC_TS_triggers.txt`），只作为任务 1 的门槛和槽位计数门槛，不分配给任何成员。
2. `PRC_TS_auto_1..7` 删除了这 32 项，只剩真正的成员自动链：此时去重后 **73 项**（阶段 1/2/3 见设计稿 §5.2；第二轮扩充到 107，见下）。阶段 1 本身只有 32 项完成后才解锁，因此这些条目此前必然已经完成；移除不改变自动链的推进节奏。
3. 这 32 个国策上的成员 `search_filters` 和 `PRC_TS_auto_N` 自动完成锁定已移除；空的 `available` 块已清理。它们恢复为原树的正常前置国策——其中 `PRC_jzdh`、`PRC_cpc_six_conference`、`PRC_quan_mian_kang_zhan`、`PRC_shi_shi_nan_liao` 原树即 `always = no`，由原 mod 的 `PRC_zhuxian.13/.23/.102` 等事件完成；其余保持原树可用性。
4. 核心圈门槛、槽位、根国策和 70 天阶段国策的逻辑保持 2026-12-14 版本：32 项齐备后 `PRC_TS_circle_root` 自动完成，然后才开放 7 个成员任命；每名成员 3 个阶段国策各 70 天自动完成并升级核心圈精神。
5. 文档重整为：本进度看板（状态/待办）+ 设计稿（当前有效规则）+ 实现记录（技术实现）；旧的分阶段流水与“待确认”项已删除或归并。

## 2026-12-19 第二轮：两组后期国策、土改事件、顾问效果（历史记录）

1. **“东方红，太阳升”后续组（14 项）已纳入。** 根 `PRC_communist_ideal` 由原版事件完成；周恩来（8 项，含根）、刘少奇（4 项）、邓小平（2 项）按原树分支整线接在基础阶段 3 之后。`PRC_wlsyrez` / `PRC_wlsybypdrez` 依次完成；`PRC_ggxmzzyjj` 改为只在 `PRC_communist_ideal` 后完成，并接 `PRC_beizhanbeihuang`。
2. **战时组（22 项）已纳入。** 根 `PRC_guo_gong_nei_zhan` 由 `PRC_zhuxian.72` 自动完成；彭德怀（6 项，人民战争线）、刘伯承（7 项，存人失地/战略相持线）、朱德（8 项，战略进攻 + 解放全中国）按分支整线接在基础阶段 3 之后。所有战时自动步骤都过 `PRC_TS_war_group_active`；`PRC_ren_min_zi_di_bing` 等 `PRC_jfzz_2`，`PRC_fqjsgs` 等 `PRC_jfzz_3`，不提前完成。陈云本轮不接新组。
3. **土地改革首次取消不再被绕过。** `PRC_gfzftdggf` 后 5 天 `PRC_zhuxian.41` 设置的 `PRC_minzumaodun` 会让第一批土改路线国策不可用；`PRC_TS.1` 现在只在 `PRC_Engage_deeply_people_lives_complete` 且 `PRC_minzumaodun` 清除后触发，等待原版 5 个民族政策决议（各 7 天）完成。
4. **政治顾问效果统一取较强分支。** 10 个自动链国策把原 `has_country_flag` 顾问分支改为 `always = yes`：`wangguanlan`（4 个土改国策）、`gaogang`（`PRC_gszgyj` / `PRC_xbjxzzc`）、`pengzhen`（`PRC_lao_dong_yu_zhi_shi`）、`wangjiaxiang`（`PRC_shzywhjy`）、`lifuchun`（`PRC_xi_bei_tie_lu_jv`）、`zhangwentian`（`PRC_pyjsrc`）。`PRC_dlswtdrgjy` 的毛泽东领袖条件不是顾问效果，未改。
5. **新增自动目标。** 自动链去重目标从 73 增加到 **107**（新增两组共 34 个此前未有的目标 + 已有 `PRC_ggxmzzyjj` 纳入新组门控）；7 个成员筛选器合计覆盖 **139** 项（107 链 + 28 核心圈 + 4 路线）。
6. **文档同步**：设计稿升至 v11，新增 §5.3–5.6；实现记录与 README 同步。

## 2026-12-19 第三轮：任务口径、两段式链与工业链

1. **前三个任务的奖励统一为核心圈槽位**：星火 2 / 整风 4 / 经营 7；`PRC_TS_slots` 改由 `PRC_TS_done_1/2/3` 重算，不再看 `PRC_mzddld` / `PRC_zheng_feng_yun_dong` 完成状态，任务也不再解锁阶段。
2. **任务 2/3 改名并重做**：任务 2 改为“整风”，完成 `PRC_zheng_feng_yun_dong`，取消 1940 开启与 1941.6.1 截止、失败重试；任务 3 改为“经营”，至少 250 座民用工厂开启，完成原版四年重工业计划（`PRC_four_year_plan_completed`）且军用工厂 > 400；任务 4 改为完成“整风”（任务 2）后开启，不等待“经营”，避免四年计划在战争期间锁定导致错过决战窗口；若任务 3 正在进行，任务 4/5 的自动开始可抢占其 active_task，任务 3 保持未完成、可战后重开。
3. **三段式链并为两段**：第 1/2 个专属国策分别开启第 1/2 段（原阶段 2、3 合并）；第 3 个不再解锁国策链，改为给 7 名成员各自的特色专长精神。21 个专属国策按成员特色重新命名（周恩来：求同存异/统一战线/折冲樽俎，等；见设计稿 §4）。
4. **工业国策链同步**：`PRC_pqslgcs`、`PRC_pxjsgr`（原版四年计划第 2 阶段前置）加入邓小平第 2 段；原版第 3 阶段还需陈云第 2 段的 `PRC_gfjswyh`，所以自动经营线需邓小平+陈云；`PRC_wcgyhgz` 自动完成需 `PRC_four_year_plan_completed`，避免触发原版 `cancel_trigger`；`PRC_ggxmzzyjj` / `PRC_beizhanbeihuang` 等待 `PRC_wcgyhgz`。
5. **计数**：自动目标 109（去重）/ 111 次调用；筛选器并集 141 = 109 + 28 + 4；基础链 74 + 东方红组 14 + 战时组（非根）21 = 109。

## 2026-12-19 第四轮：覆盖补全、周恩来转向、西部战略决议门控

1. **释放周恩来右上政治线**：`PRC_mzddld` → `PRC_cpc_shi_wu` → `PRC_gmtyzx` → `PRC_zxqgdz` → `PRC_tzxcgz` → `PRC_dang_ling_dao_yi_qie` → `PRC_mzjzzyz`，`PRC_sjlymdl` → `PRC_lcjgmdz` → `PRC_gzwmdxx` → `PRC_zdddzf` → `PRC_zheng_feng_yun_dong` → `PRC_dlswtdrgjy` 共 13 项移出周恩来自动目标、`FOCUS_FILTER_PRC_ZHOU`、`PRC_TS_auto_1` 锁定；改由玩家手动完成。任务 2“整风”仍以 `PRC_zheng_feng_yun_dong` 完成结算，不再有 `PRC_TS_active_task = 2` 的自动日期门控。
2. **周恩来改接右下**：第 1 段 5 项情报线（`PRC_gjzzbwj` → `PRC_zhong_yang_she_hui_bu` → `PRC_zhong_yang_qing_bao_bu` → `PRC_zytbgzwyh` → `PRC_xbrmzfaqzb`）；第 2 段为外交/对外扩张（`PRC_da_mo_feng_sha`、五个决议门控、`PRC_cqsyxmly` / `PRC_xzyscgm` / 蒙古、内蒙古、外交收尾等）。东方红 8 项仍归周恩来。
3. **五个扩张国策改决议门控**：`PRC_xbgmzlfz`、`PRC_jie_fang_xin_jiang`、`PRC_jie_fang_xi_zang`、`PRC_llwlbt`、`PRC_xi_kang_shi_wu` 不自动完成；`PRC_TS_westward_group` 在 `PRC_TS_auto_1` + `PRC_da_mo_feng_sha` 后出现，五决议各调用 `complete_national_focus`，原版事件生效后 `PRC_TS_auto_1` 才继续其后续国策。未点决议只会等待相关分支，不会死锁。
4. **32 前置之外 79 个漏项**：73 个进入过滤/自动补全（刘少奇 19、邓小平 9、陈云 1、朱德 17、彭德怀 3、周恩来 24）；79 项内余下 4 个玩家/事件根（`PRC_dfh_tys`、`PRC_War_of_Liberation`、`PRC_guo_gong_nei_zhan`、`PRC_cpc_new_china`）及 2 个不可达子节点 `PRC_ygmdjq` / `PRC_chtyzx` 不纳入；另把原先已筛选但不可达的 `PRC_chi_jiu_kang_zhan` 一并移除。合计 3 个不可达旧互斥枝不再筛选/锁定。
5. **修复东方红前置死链**：刘少奇补 18 项（`PRC_ge_ming_xin_pian_zhang` 起，含 `fa_dong_qun_zhong`、`chdfxb`、`shzyhqx`、`xsdzgrm`、`wlglmhdwl` 等）；邓小平补 9 项（`gong_si_he_ying`、`da_sheng_chan_yun_dong` 等）、陈云补 `PRC_xbdytkzzc`；朱德/彭德怀补其漏项。`PRC_shzyhqx` / `PRC_xsdzgrm` 等原版互斥条通过 `complete_national_focus` 依次完成（既有约定）。
6. **军队路线保持互斥且前置先行**：`PRC_TS.2` 不再在刘伯承第 2 段提前弹；三条最终路线的 8 项前置（`PRC_ji_xie_hua_gai_zhuang`、`PRC_zztkscyf`；`PRC_xdhbbbd` → `PRC_wssszzs`、`PRC_hchbbjs`；`PRC_xdhpbbd` → `PRC_cpc_army_pbxx`、`PRC_huo_pao_xian_dai_hua`）全部完成后，才由朱德链在 stage2 触发。事件只完成所选路线；另两条互斥路线不补齐，三条路线保留筛选器与 `PRC_TS_auto_2` 锁定。选线后先完成 `PRC_xdhrmgmjd`（原版 OR），再进入战时组；其余 12 项军事补全在战时组之后进行。
7. **计数**：自动目标 **160**（162 次调用，去重 160）；筛选器并集 **200** = 160 自动 + 28 核心圈专属 + 12 非自动（5 个西部战略门控 + 4 个原版事件节点 + 3 条军队路线）；未覆盖 53 = 32 前置 + 13 已释放玩家政治线 + 4 玩家/事件根 + 3 不可达互斥枝 + 1 核心圈根。

## 2026-12-19 第五轮：时间门控与阶段顺序修复

1. **根因：on_daily 每国各执行一次。** 原来 `on_daily` 里再 `every_country` 筛 PRC，导致 `PRC_TS_daily` 每天被调用约“国家数量”次，35 天/70 天倒计时在几天内被耗尽。已改为 `on_daily_PRC` / `on_daily_GER` / `on_monthly_GER`；`on_startup` 仍用 `every_country`（其默认 scope 为 none）。
2. **严格串行阶段顺序**：任命 → 70 天 → 第 1 个专属 → 第 1 段普通链全部完成 → 70 天 → 第 2 个专属 → 第 2 段普通链全部完成 → 70 天 → 第 3 个专属。新增 `PRC_TS_stage1_norm_done_1..7` / `PRC_TS_stage2_norm_done_1..7`；阶段 2/3 的专属计时只在上一段普通链结束后递减；`PRC_TS_stage_timer_i` 不再 parallel 起跑。
3. **日志报错修复**：`PRC_TS_finish_4` 曾写在 `limit` 内（Invalid trigger），已移出；5 处 `political_power >` 改为 `has_political_power >`。
4. 计数不变：自动目标 160（162 次调用）、筛选器并集 200、中英文 key 各 290。

## 2026-12-19 第六轮：专属国策点击/倒计时提示、shine 高亮与整风去日期限制

1. **点击/悬停提示（仿超级苏联）**：21 个专属国策的 `available` 改成按状态分支的 `custom_override_tooltip`：未任命、未轮到、等待上一段普通链、倒计时（显示 `剩余 X/70 天` 与本阶段效果）、已完成。新增 7 个中英 key（`PRC_TS_stage_countdown_1/2/3_tt`、`completed`、`not_assigned`、`wait_prev`、`wait_norm`）。
2. **高亮效果**：每日末尾运行 `PRC_TS_update_shine`，仅当前正在 70 天倒计时的专属国策 `activate_shine_on_focus`，其余用 `deactivate_shine_on_focus` 熄灭；仅视觉提示，不改变自动完成逻辑。
3. **整风去时间限制**：移除原版 `PRC_sjlymdl`（1937.8.1）、`PRC_lcjgmdz`（1938.6.1）、`PRC_gzwmdxx`（1939.9.1）、`PRC_zdddzf`（1940.1.1）四个 `date >` 条件；满足国策前置后可立即沿玩家政治线推进整风，不必等到 1940 年。
4. 计数：自动目标 160 / 筛选器并集 200 不变；中英文 key 各 **290**（+7）。

## 2026-12-19 第七轮：普通国策当前目标也显示剩余天数与 shine

1. **只读预选当前普通国策**：`PRC_TS_find_normal_target_1..7` 在 daily 末尾复制各成员 `PRC_TS_auto_i` 的条件链，命中分支只写入 `PRC_TS_normal_target_i = 全局目标序号`（0 = 无进行中目标）；事件/flag 等副作用已从副本剔除，不会提前触发 `PRC_TS.1/.2/.3` 或设置事件 flag。
2. **剩余天数提示**：160 个自动目标（162 条归属分支，含 `PRC_ybxdzz`、`PRC_gong_ye_xian_dai_hua` 两个共享节点）的 `available` 已包当前目标分支：命中时用 `PRC_TS_normal_countdown_tt` 显示“剩余 X/35 天”，不再显示原自动锁定说明。
3. **普通国策 shine**：`PRC_TS_update_normal_shine` 每日只给当前普通目标 `activate_shine_on_focus`，其余 159 个 `deactivate_shine_on_focus`；与 70 天专属国策的 shine 互不影响。
4. 中英 key 各 **291**（+1 普通国策倒计时 key）；自动目标 160 / 筛选器并集 200 不变。

## 2026-12-19 第八轮：修复刘少奇土改事件未及时弹出

> 第九轮已把该轮专用的 `PRC_TS_try_land_event` 统一重构为 `PRC_TS_try_route_events` 的次日 pending 机制，见下一节。

1. **存档核对**：当前 1938-04-24 存档中 `PRC_TS_circle_liu_shaoqi_stage_2` 已完成，`PRC_Engage_deeply_people_lives_complete=1`，`PRC_minzumaodun=0`，`PRC_TS_land_event_fired=0`，`PRC_TS_timer_5=17` 天、`PRC_TS_stage_timer_5=70`。对照 1938-04-01 自动存档（stage2 未完成、timer5=6 天），stage2 约 04-06 才完成，因此旧逻辑下一次 `PRC_TS_auto_5` 要等到 05-11 的 35 天计时；事件确实会弹，但空窗期没有当前普通目标提示，表现为“卡死”。
2. **修复**：daily 末尾新增 `PRC_TS_try_land_event`：`PRC_TS_member_assigned_5=1`、`PRC_TS_circle_liu_shaoqi_stage_2` 完成、`PRC_Engage_deeply_people_lives_complete` 已设置、`PRC_minzumaodun` 已清除、land 路线/事件 flag 均未设置时，**立即** `set_country_flag = PRC_TS_land_event_fired` 并触发 `PRC_TS.1`，不再等下一轮 35 天计时。`PRC_TS_auto_5` 的事件分支保留兜底。
3. **防绕过门控**：`PRC_kzsmyd`、`PRC_jflkdz` 在 `PRC_TS_auto_5` 与 `PRC_TS_find_normal_target_5` 中加 `PRC_TS_route_land_revolution` / `PRC_TS_route_land_moderate` 门控；事件已弹未选线时不会提前完成或把 kzsmyd 当作当前目标。
4. 计数不变：自动目标 160 / 筛选器并集 200 / 中英 key 291；本修复不改 `available` 数量。

## 2026-12-19 第九轮：事件类进度统一次日触发，事件完成立即推进下一项

1. **三类路线事件统一**：`PRC_TS.1`（土地）/`PRC_TS.3`（教育）/`PRC_TS.2`（军队）不再由 `PRC_TS_auto_*` 在 35 天计时到期时触发。daily 末尾 `PRC_TS_try_route_events` 用 `PRC_TS_event_{land,edu,army}_ready` 检查条件；满足当天只挂 `PRC_TS_*_event_pending`，**下一次 daily 仍满足**才清 pending、设 `PRC_TS_*_event_fired` 并触发事件；条件失效则清 pending。
2. **auto 链中的事件触发已移除**：原来自动链里的 `set_country_flag`/`country_event` 已删，改为空等待分支；land 的 `kzsmyd`/`jflkdz` 路线门控保留；army 的八项齐全分支改为“尚无任何 army 路线最终 focus 完成”的等待门控；edu 保留 `NOT route_edu_*` 等待分支。
3. **完成后立即推进**：`PRC_TS.1`/`.3`/`.2` 的 7 个选项在设置路线、完成该路线首个国策后，立即调用对应 `PRC_TS_auto_5` / `PRC_TS_auto_3` 完成下一项普通国策，并把 `PRC_TS_timer_5` / `PRC_TS_timer_3` 重置为 35 天，同时调用 finder 与普通 shine 刷新提示。
4. 计数不变：自动目标 160 / 筛选器 200 / 中英 key 291；事件流程未改 `available` 结构。

## 2026-12-19 第十轮：经营完成条件改 OR；决战任务可见化与手动兜底

1. **经营完成条件由 AND 改 OR**：`PRC_TS_daily` 的完成判定现为 `OR = { has_country_flag = PRC_four_year_plan_completed; num_of_military_factories > 400 }`；250 民用工厂的开启门槛不变。中英文 `PRC_TS_task_3_desc` 同步改为“或”。
2. **决战自动进行但此前无界面**：存档看 1941-06-01 02 时 `PRC_TS_active_task=3`、`PRC_TS_done_2=1`、`PRC_TS_done_4=0`，而 18:00 中华民国对西北人民政府（PRC）宣战后，代码会在下一 daily 将 active_task 自动切 4；但任务 1–3 有任务决议，任务 4/5 一直没有可见条目，玩家只能看到“经营”未完成、看不到“决战”，因此表现为“自动解锁没实现”。
3. **新增 `PRC_TS_task_4` 任务决议**：整风完成后可见；`date > 1941.6.1`、`has_war_with = CHI` 且 `OR = { PRC_TS_idle; PRC_TS_active_task = 3 }` 时可用，点击调用 `PRC_TS_start_4`。daily 的自动启动与抢占经营逻辑保留，手动入口是兜底。
4. 中英 key 各 **293**（+2：`PRC_TS_task_4` / `_desc`）；自动目标 160 / 筛选器 200 不变。

## 2026-12-19 第十一轮：决战补发经营奖励；速胜完成与限时政治点/稳定度奖励

1. **补发经营奖励**：`PRC_TS_start_4` 开头与 daily 的 `active_task = 4` 分支都会检查 `done_3 = 0` 且 `PRC_TS_jingying_complete_ready`（四年计划完成或军用工厂 >400）；命中则 `PRC_TS_grant_task3_reward`：`done_3 = 1`、加 `BH3_TS_PRC_jingying_blessing`、`PRC_TS_slots = 7`。手动点任务4、自动抢占经营和已经 `active_task=4` 的旧存档都能补发（该存档 active_task=3、军工厂 >400，符合情况）。
2. **速胜也算完成决战**：`PRC_TS_civil_war_won = OR { CHI has_capitulated; has_global_flag = IAR_China_cpc_win }`。任务4中若 `hold_days > 89` 仍走原 `PRC_TS_finish_4`（原奖励）；否则若已胜利，走 `PRC_TS_finish_4_fast`：`done4=1`、清 defense flag，**不再发策反解锁**，改发 `BH3_TS_PRC_juezhan_victory_blessing`（180 天，政治点获取 +20%、稳定度 +10%）。
3. `PRC_TS_war_group_active` 对 `IAR_China_cpc_win` 的判断改为 global flag（原版 `PRC_zhuxian.71` 用 `set_global_flag`；此前用 country flag 一直是假），并保留 country flag 兼容。
4. 中英 key 各 **295**（+2 速胜祝福名称/说明）；自动目标 160 / 筛选器 200 不变。

## 2026-12-19 第十二轮：远征收尾——原版台湾/反法西斯、空军数值重做、12 项海空专属奖励

1. **删除重复决议**：移除 `PRC_TS_reclaim_taiwan`、`PRC_TS_join_anti_fascist` 及 `PRC_TS_taiwan_unlocked` / `PRC_TS_anti_fascist_unlocked` / `PRC_TS_anti_fascist_joined` / `PRC_TS_taiwan_recovered` 引用；Task5start 不再设置台湾/反法西斯 flag。
2. **改接原版判定**：台湾仍看 `controls_state = 524 / 1114`（原版 `PRC_Claiming_against_Japan_taiwan` → `PRC_zhuxian.69/70`）；反法西斯看 `has_completed_focus = PRC_ytzbjzz` / `PRC_sjrmdffxsdz` 或与 GER/ITA 开战。`PRC_TS_finish_5` 的 OR 已更新。
3. **空军数值**：`BH3_TS_PRC_air_1..8` 改为参考 1941.7 五国空军加成的累计 8 段（24 个修正项）；最终总值对空攻击 +30%、防御 +30%、机动 +25%、最大速度 +15%、航程 +20%、对空探测 +20%、任务效率 +20%、制空权任务效率 +20%、制空权 +10%、密接支援效率 +25%、地面支援 +25%、对地攻击 +15%、对海任务效率 +15%、对海轰炸 +15%、对海瞄准 +15%、对地轰炸瞄准 +10%、战略轰炸 +20%、训练经验 +30%、王牌 +30%、事故 -25%、任务经验 +20%、受损经验 -20%、夜间/恶劣天气 -20%。详表见设计稿 §5。
4. **4 个专属设计团队（MIO 修订）**：删除 `common/ideas/PRC_TS_air_navy_designers.txt` 的旧式 `designer=yes` idea；新增 `common/military_industrial_organization/organizations/PRC_TS_air_navy_organizations.txt`，用 4 个新 MIO `include` 德国式重做 IAR 模板：人民航空工业局（`IAR_plane_1_organiztion`，战斗机）、东北航空制造厂（`IAR_cas_1_organiztion`，近距支援）、人民海军江南造船所（`IAR_capital_1_organiztion`，主力舰）、人民海军大连造船厂（`IAR_screen_1_organiztion`，屏卫舰）；数值偏德国式均衡收益+产能加成，不用美国高数值+高造价模板；`allowed = { tag = PRC }`，`available = { PRC = { has_country_flag = <对应 designer flag> } }`。不修改也不解锁原 PRC 原版 MIO。
5. **8 个专属顾问/总司令**：`common/characters/PRC_TS_air_navy_characters.txt`，air_chief 2（王弼、刘善本）、navy_chief 2（张爱萍、林遵）、high_command 4（徐深吉、聂凤智 air ledger；邓兆祥、方强 navy ledger）。与 4 制造商均由 `PRC_TS_air_finish_1..6` / `PRC_TS_navy_finish_1..6` 逐级解锁，7–8 只有精神升级。
6. 中英 key 各 **307**（295 − 4 旧决议 + 16 新设计师/顾问 name/desc）；自动目标 160 / 筛选器 200 不变。

## 核心圈当前规则速查

- **开启门槛**：31 项 → “星火”可开启；完成 `PRC_zyzzjkdhy` → “星火”完成；32 项全完成 → 根国策 `PRC_TS_circle_root` 自动完成；槽位由任务 1 的完成状态给 2 个。
- **槽位**：“星火”=2、“整风”=4、“经营”=7（按 `PRC_TS_done_1/2/3`）；`PRC_TS_daily` 每日重算。任务奖励只有槽位，不解锁阶段。
- **成员簇**：根国策 (58,8)；七列 x=52/54/56/58/60/62/64，依次为周恩来、刘伯承、朱德、彭德怀、刘少奇、邓小平、陈云；y=10 任命，y=11/12/13 第 1/2/3 个专属国策。
- **专属国策**：每名成员 3 个，按成员特色命名，`cost=10`、`available` 为动态 `custom_override_tooltip` 且恒为不可点（`always=no`），点击/悬停显示状态、剩余天数与效果。严格串行：任命后 70 天→第 1 个专属→第 1 段普通链全部完成→70 天→第 2 个专属→第 2 段普通链全部完成→70 天→第 3 个专属。前两个分别开启第 1/2 段；第 3 个只升级精神 III 并给 `BH3_TS_PRC_legacy_<成员>` 特色专长。每个完成后重置 35 天普通链计时器（原 `PRC_TS_stage_unlocked_*` 已移除）。
- **普通国策链**：每名成员 35 天/项；两段式（原阶段 2、3 合并）；路线互斥通过事件选择；基础链见设计稿 §5.2，两组后期国策见 §5.3–5.4；周恩来改接情报/外交/扩张，右上政治线 13 项归玩家手动；西部五个扩张点由 §5.7 决议门控。每日 `PRC_TS_find_normal_target_1..7` 预选当前普通目标（不执行事件/flag），其 `available` 显示剩余 X/35 天；`PRC_TS_update_normal_shine` 只高亮该目标。三个路线事件不占 35 天回合：条件满足次日由 `PRC_TS_try_route_events` 触发；事件选项完成后立即推进下一项并重置 35 天计时。
- **后期新组**：东方红后续组（周恩来/刘少奇/邓小平）和战时组（彭德怀/刘伯承/朱德）在满足原版门槛后沿成员链继续；两组均按分支整线归属。**第四轮后自动目标 160（162 次调用）**：原 109 去重目标 - 释放政治线 13 + 补全 64 = 160（3 条互斥军队路线保留筛选与自动锁定，由事件完成）；`PRC_ggxmzzyjj` 仍归东方红组。共享节点仍为 `PRC_ybxdzz`、`PRC_gong_ye_xian_dai_hua`；`PRC_ge_ming_xin_pian_zhang` 已纳入刘少奇第 1 段。土改首次取消与顾问效果统一见 §5.5–5.6。

## 已验证（静态）

- 第五轮：`on_actions/BH3_TS_on_actions.txt` 已无裸 `on_daily`，使用 `on_daily_PRC`、`on_daily_GER`、`on_monthly_GER`；`PRC_TS_stage1_norm_done_1..7` 与 `PRC_TS_stage2_norm_done_1..7` 定义/引用各 14 处；阶段 2/3 专属计时已挂 `PRC_TS_stage1_norm_done_*` / `PRC_TS_stage2_norm_done_*`。
- 第五轮：`PRC_TS_finish_4` 不再位于 `limit` 内；`PRC_TS_challenges.txt` 无 `political_power >`，5 处已改 `has_political_power >`。

- 括号平衡：`PRC_TS_effects.txt`、`prc.txt`、`PRC_TS_circle_ideas.txt`、`PRC_TS_core.gfx`。
- `prc.txt` 共 253 个 focus、ID 唯一、绝对坐标无碰撞；29 个 `PRC_TS_` 核心圈国策（1 根 + 7 任命 + 21 专属国策）。
- 32 项开启前置：`PRC_TS_auto_*` 中出现次数为 0，`search_filters` 中为 0，自动锁定为 0。
- 7 条自动链的 **160** 个去重目标（162 次调用）归属与成员筛选器/自动锁定一致；筛选器并集 **200**（160 自动 + 28 核心圈专属 + 12 非自动：5 个西部战略门控 + 4 个原版事件节点 + 3 条军队路线），不含 32 项开启前置；32 项前置过滤/自动/锁定均为 0。
- 新组 36 项（东方红 14 + 战时 22）保持：`PRC_communist_ideal` 仍由周恩来链兜底；`PRC_guo_gong_nei_zhan` 由事件完成、不进自动链；`PRC_TS_war_group_active` 仍被 21 个战时步骤引用；顾问分支替换 10 个国策；土地路线事件门控不动。
- 第四轮新文件：`common/decisions/PRC_TS_westward_decisions.txt`（5 决议）、`PRC_TS_categories.txt` 新分类；中英文各新增 12 个 key；5 个门控国策均审查过 `FOCUS_FILTER_PRC_ZHOU` + `PRC_TS_auto_1` 锁定。
- 21 个核心圈精神 + 7 个专长精神：定义、引用、中英文 key 全部对应；30 个核心圈 sprite 均有定义，纹理存在。
- 中英文 localisation 各 307 个 key（不含文件语言头行，含历史沿用 key、第六轮 7 个专属 tooltip key、第七轮 1 个普通国策 tooltip key、第十轮 2 个决战任务 key、第十一轮 2 个速胜祝福 key；第十二轮删 4 旧决议 key、增 16 制造商/顾问 key），集合一致。
- 第六轮：21 个专属国策 `available` 已全部改为动态 `custom_override_tooltip`，`grep` 到 21 个 `PRC_TS_stage_countdown_*` 引用；7 个新 key 中英齐全；`PRC_TS_update_shine` 在 daily 末尾调用；`prc.txt` 已无 `date > 19xx`；`PRC_sjlymdl`/`PRC_lcjgmdz`/`PRC_gzwmdxx`/`PRC_zdddzf` 可用性不再受日期限制。
- 第七轮：`PRC_TS_find_normal_target_1..7` 定义/调用各 7、`PRC_TS_update_normal_shine` 每日调用；160 个自动目标全部有 `PRC_TS_normal_target_*` 的 `available` 分支，共 162 条（2 个共享节点额外各 1）；finders 的 `set_variable` 共 169（162 目标赋值 + 7 清零）且无事件/flag 副作用；中英 key 各 291。
- 第八轮：存档状态验证通过（stage2 完成、民族问题 flag、timer5 剩17天）。
- 第九轮：`PRC_TS_try_route_events` 定义/调用各 1；3 个 `PRC_TS_event_*_ready` 触发器各 1 定义 2 引用；effect 文件中只余 3 条来自 handler 的 `country_event`（auto 链触发清零）；`events/PRC_TS_events.txt` 7 个选项各含 auto 调用、timer=35、finder、shine；3 个 pending flag 均有挂起/次日触发/清 pending 路径；括号平衡，key 291 不变
- 第十轮：任务 3 完成 limit 为 `OR = { PRC_four_year_plan_completed; num_of_military_factories > 400 }`；`PRC_TS_task_4` 决议已加入 `PRC_TS_challenge_group`，visible=done2=1 且 done4=0，available 含 1941.6.1/CHI战争/任务空闲或 active_task=3；中英 `PRC_TS_task_3_desc` 已改“或”，新增 `PRC_TS_task_4` 与 `_desc`，key 各 293；括号平衡，自动目标/筛选器计数不变。
- 第十一轮：新增 `PRC_TS_jingying_complete_ready`（1 定义 3 引用）、`PRC_TS_civil_war_won`（1 定义 1 引用）、`PRC_TS_grant_task3_reward`（1 定义 3 引用）、`PRC_TS_finish_4_fast`（1 定义 1 引用）；`BH3_TS_PRC_juezhan_victory_blessing` idea 与 180 天 `add_timed_idea` 已接；中英 key 各 295；括号平衡。
- 第十二轮：删除 `PRC_TS_reclaim_taiwan` / `PRC_TS_join_anti_fascist` 2 决议与 4 旧 flag 引用；`PRC_TS_finish_5` 改用 `PRC_ytzbjzz` / `PRC_sjrmdffxsdz` / GER-ITA 交战；`BH3_TS_PRC_air_1..8` 24 项求和核对；新增 4 个德国式 MIO 设计团队（旧 legacy designer idea 已删）、8 顾问 character、12 个 unlock flag（air/navy finish1–6）；中英 307 key 集合一致；括号平衡，自动目标/筛选器不变。
- 之前已有的脚本引用、括号、focus 数量等检查仍通过。

## 下一步：实机验证清单

1. 用正确加载顺序进入游戏（帝国雄心 3672464695 → BH3 主 mod → ER → BH3_TrueSelf 最后），确认国策树看到核心圈七列结构与 29 个节点。
2. 点开 7 个成员筛选器：应看到 200 项（自动链 160 + 核心圈专属 28 + 非自动 12：5 个西部战略门控 + 4 个原版事件节点 + 3 条军队路线），**不应出现 32 项开启前置**；13 个右上政治线已无筛选、可玩家手动完成；3 个不可达旧互斥枝不应出现。核心圈前置仍按原树正常可点，4 个原树事件前置（jzdh / cpc_six / quan_mian / shi_shi_nan_liao）能由原事件完成。
3. 完成前 31 项后“星火”可开启；完成 `PRC_zyzzjkdhy` 后“星火”完成并计 2 槽；32 项全完成 → 根国策自动完成；确认槽位只随任务 1/2/3 变为 2/4/7。
4. 任命周恩来后约 70 天，第 1 个专属国策“求同存异”自动完成：核心圈精神 I、普通链计时器重置 35 天；第 1 段从 `PRC_gjzzbwj`（中央保卫局）开始，按 35 天/项依次完成 5 项情报线；全部完成前不应出现第 2 个专属国策；5 项完成后等 70 天，第 2 个专属“统一战线”才完成并开启第 2 段；第 2 段全部完成后等 70 天，第 3 个“折冲樽俎”才完成并给专长。
5. 点击/悬停任一专属国策：未任命 / 未轮到 / 等待普通链 / 倒计时 / 已完成 的状态提示应正确；倒计时期间应显示“剩余 X/70 天”和阶段效果，当前倒计时的专属国策应有 shine 高亮，等待或完成时无高亮。
6. 整风线：`PRC_sjlymdl`、`PRC_lcjgmdz`、`PRC_gzwmdxx`、`PRC_zdddzf` 不再显示日期不可用提示；完成前置后可一路点到 `PRC_zheng_feng_yun_dong`，无需等到 1940。
5. “星火”后开启“整风”，玩家手动沿原政治线完成 `PRC_zheng_feng_yun_dong` 后得 4 槽（先点任务决议启动；不再有 `PRC_TS_active_task = 2` 的自动日期门控）。达到 250 民用工厂后开启“经营”，完成原版四年计划（`PRC_four_year_plan_completed`）**或**军用工厂 > 400 得 7 槽，并验证任务 3 不是任务 4 的前置：完成“整风”后，1941.6 内战开战即可启动“决战”。
6. 检查军队路线：三路线八项前置全部完成前不得弹 `PRC_TS.2`；八项完成后由朱德链触发，选线后只完成所选路线并立即完成 `PRC_xdhrmgmjd`，另两条互斥路线不完成。刘少奇第 2 段的 `PRC_TS.1/.3` 事件只弹一次，选线后链按分支继续。
7. 土改：`PRC_gfzftdggf` 后 5 天确认 `PRC_zhuxian.41`、`PRC_minzumaodun` 和民族政策决议出现；在 5 个决议完成前，`PRC_TS.1` 不应弹出、`PRC_msdztd` / `PRC_whtdzc` 不应被自动完成；清 flag 后才走到路线选择。
8. 确认刘少奇第 2 段完成教育后能自动补完 DFH 原树前置（`PRC_fa_dong_qun_zhong` → ... → `PRC_yxdzgrm`），`PRC_dfh_tys` 可由玩家点到；完成后东方红组 14 项按周恩来→刘少奇→邓小平链推进；完成 `PRC_zhuxian.72` 后确认战时 22 项按彭德怀/刘伯承/朱德推进，`PRC_jfzz_2/3` 与 `PRC_TS_war_group_active` 门控生效；`PRC_wcgyhgz` 未在四年计划完成前自动完成。
9. 确认“整风”无 1941.6.1 截止或重试，“经营”的 250 民用工厂门、四年计划/400 军工厂二选一完成、决战与远征要素正常；确认 `PRC_pqslgcs`/`PRC_pxjsgr` 自动完成且被邓小平筛选器覆盖。
9a. 决战开始时若经营已满足完成条件，应立刻补发 7 槽与经营祝福并置 done3=1（1941.6.1 存档 active_task=3、军工厂约 1185 即属此情形）；若 90 天内击溃 CHI / 取得 `IAR_China_cpc_win`，应走速胜分支完成决战并发 180 天政治点/稳定度祝福，不要求拖满 90 天。
10. 完成 `PRC_da_mo_feng_sha` 后应出现 `PRC_TS_westward_group` 五个决议：先点“落实西北革命战略方针”，再按需要点解放新疆/西藏/联络乌兰巴托/西康；不点决议时其他自动链与政治线正常、不会死锁；`PRC_jie_fang_xin_jiang` 等完成后相关后续才自动推进。
11. 确认 `PRC_TS.2` 弹窗时三路线的 8 项前置均已完成；未选的两条互斥路线保持锁定；`PRC_xdhrmgmjd` 紧随选线自动完成，随后才推进战时组。
12. 普通国策进行中：在 35 天倒计时期间查看该成员当前目标（如周恩来第 1 段 `PRC_gjzzbwj`），应显示“剩余 X/35 天”和 shine 高亮；计时到期完成该项后，下一条普通国策自动变为新的当前目标；等待专属国策或事件时不应高亮。
13. 刘少奇土改路线：在 `PRC_TS_circle_liu_shaoqi_stage_2` 完成、`PRC_Engage_deeply_people_lives_complete` 已设置且 `PRC_minzumaodun` 已清除的当天只挂 pending，**次日**弹 `PRC_TS.1`；选线后立即自动完成下一项普通国策，随后按对应路线继续，未选线时 `PRC_kzsmyd`/`PRC_jflkdz` 不得自动完成。
14. 教育/军队路线事件同样验证：条件满足当天挂起、次日弹；事件选项选定路线后立即完成下一项普通国策并重新从 35 天计时。
15. 远征：确认不再出现自建“和平声索台湾/参加世界反法西斯战争”决议；完成原版 `PRC_ytzbjzz`（或与 GER/ITA 交战时）及原版台湾声索后，任务 5 能按原版途径结算；8 段空军数值累计应为 24 项；阶段 1–6 依次解锁对应制造商、军种顾问、总司令（空军与海军各 2+2+2），7–8 仅精神升级。

## 尚未实现 / 已知限制

- 独立 `PRC_TS_defection` 决议分类（当前三档策反与任务决议同在 `PRC_TS_challenge_group`）。
- `common/focus_inlay_windows/PRC_TS_inner_circle.txt`、`interface/PRC_TS_inner_circle.gui` 及成员总览面板/集中倒计时 UI（单个国策的倒计时已用 tooltip 实现）。
- 空军/海军建设计划的机场、航空工业、海岸州、船坞、海军基地等建筑前置。
- 远征军派遣的具体校验。
- 自动链用 `complete_national_focus` 绕过前置/可用性，且部分链外前置原本就不在链中；这是既有设计假设，需要实机确认。
- 目前没有实机日志或截图证据；以上“通过”仅指静态校验。

## 文件索引

- `compat/BH3_TrueSelf/README.md` — 兼容层说明与加载方式。
- `docs/BH3_真我刻印_PRC任务设计.md` — 当前 PRC 设计（v21）。
- `docs/BH3_真我刻印_德国任务设计.md` — 德国设计（已实现）。
- `docs/BH3_真我刻印_实现记录.md` — 当前架构、实现范围和校验记录。

## 简要变更记录

- **2026-12-19**：32 项开启前置从成员链、筛选器、自动锁定中全部剥离；修复文档状态并整理本进度看板。
- **2026-12-19（追加）**：纳入东方红后续组 14 项与战时组 22 项；保留土改首次取消门槛；10 个顾问分支统一取强效果。
- **2026-12-19（第三轮）**：前三个任务奖励统一为槽位；任务 2/3 改名“整风”/“经营”并改条件；三段式链缩为两段，第 3 专属国策改为成员特色专长；工业链补入 `PRC_pqslgcs`/`PRC_pxjsgr` 并门控 `PRC_wcgyhgz`。
- **2026-12-19（第四轮）**：32 项前置外的 79 个漏项补入 73 个，自动目标 109→160、筛选器并集 141→200；周恩来原右上政治线 13 项释放给玩家（整风改手动），改接右下情报/外交/扩张；5 个西部扩张国策改为 `PRC_TS_westward_group` 决议门控；`PRC_xdhrmgmjd` 按原版 OR 在任一军队路线后自动；移除 3 个不可达旧互斥枝的筛选/锁定。
- **2026-12-19（第五轮）**：修复 `on_daily` 每国各执行一次导致 35/70 天计时被加速耗尽；改用 `on_daily_PRC` / `on_daily_GER` / `on_monthly_GER`；阶段严格串行为“1 专属→1 普通→2 专属→2 普通→3 专属”；修复 `PRC_TS_finish_4` 与 5 处 `political_power` 报错。
- **2026-12-19（第六轮）**：专属国策加入点击/悬停状态与剩余天数提示；当前倒计时专属国策 shine 高亮；移除整风线 4 个原版日期门控。
- **2026-12-19（第七轮）**：普通国策当前目标也显示剩余 X/35 天与 shine 高亮；新增只读目标预选，不改变 35 天自动链和事件触发。
- **2026-12-19（第八轮）**：修刘少奇土改事件未及时弹出；`PRC_kzsmyd`/`PRC_jflkdz` 加土地路线 flag 门控。
- **2026-12-19（第九轮）**：三个路线事件统一次日触发（pending flag + daily `PRC_TS_try_route_events`），不再受 35 天计时限制；事件选线完成后立即推进下一项普通国策并重置 35 天计时。
- **2026-12-19（第十轮）**：经营完成改为四年计划/400 军工厂二选一；新增 `PRC_TS_task_4` 决战任务决议（开战后可见可点，自动启动与抢占经营保留），补任务4本地化。
- **2026-12-19（第十一轮）**：决战开始补发已满足条件的经营奖励；90 天内击溃 CHI 也算完成决战，速胜改发 180 天政治点/稳定度加成；修正 war_group_active 的全球胜利 flag 判断。
- **2026-12-19（第十二轮）**：远征改接原版台湾/反法西斯路线（删重复决议）；按五国参考重做 8 段空军数值；新增海空军各 2 制造商 + 2 军种顾问 + 2 总司令，按建设阶段解锁。
- **2026-12-14**：按截图重排开启前置与成员链；核心圈七列排版 + 21 个 70 天专属国策（当时为三阶段）+ 核心圈精神；断点修复。
- **2026-12-12**：德国与 PRC 首版任务落地。
