# 【真我】刻印：德国国家任务设计草案 v7（双路线）

日期：2026-12-12
状态：已实现（2026-12-12），待实机验证；进度见 [BH3_真我刻印_进度.md](BH3_真我刻印_进度.md)
版本：v7（东方不再要求公海；同盟路线清理历史线修正并暂停自动对苏）
命名规范：任务统一为 “XX”的挑战；奖励统一为 “XX”的祝福
核心原则：奖励优先改变国家已有机制的运行方式；任务奖励必须能在当前路线内发挥作用，不能等玩家结档后才到账。

## 一、本次修改

1. 德国最后两个刻印改为服务两条路线：
   - “东方”：历史线，打败法国后直接对苏开战。
   - “同盟”：先彻底解决西方同盟，再回头对苏作战。
2. 删除原“千年”任务，因为德国玩家通常在打完苏联后结档，终局奖励没有使用场景。
3. 两条路线互斥：开启其中一条后，另一条不再可开启。
4. 前三个任务保持不变：
   - 铁血：军备动员债务机制
   - 闪电：总动员 +365 天
   - 公海：特殊航母模块（登陆准备阶段发放）

## 二、五个任务总览

| # | 任务 | 路线 | 完成目标 | 奖励机制 |
|---|---|---|---|---|
| 1 | “铁血”的挑战 | 共通 | 军备重整进度、低债务、扩军 | 债务重组 + 军备动员晋级 |
| 2 | “闪电”的挑战 | 共通 | 波、法投降 | 总动员 +365 天 |
| 3 | “公海”的挑战 | 共通 | 完成“铁血”后独立开启；Z计划第三阶段 + 至少 1 艘航母 | 特殊航母模块 |
| 4 | “东方”的挑战 | 历史线 | 对苏开战并控制三座关键城市；不要求完成公海 | 动员人民常驻化 + 战争动员度 |
| 5 | “同盟”的挑战 | 先西后东线 | 英国投降、美国退出战争、法国投降，且苏联未开战 | 总动员永续 + 取消到期惩罚 |

## 三、共通任务

### 1. “铁血”的挑战

开启：

- 德国；
- 已完成国策“四年计划”，战争经济机制已初始化；
- 或 1937-01-01 后保底开启。

完成：

- GER_rearm_progress >= 40；
- GER_debt_burden <= 30；
- 陆军师 >= 80；
- 军用工厂 >= 40。

奖励：“铁血”的祝福

- GER_debt_burden -20；
- GER_fiscal_reserve +100；
- GER_rearm_progress +10；
- 刷新 GER_war_economy_update_industry；
- 军备动员阶段晋级：
  - GER_Imbalanced_arms_mobilization_1 -> _2；
  - _2 -> _3；
  - 已是 _3 则额外 GER_debt_burden -10；
- GER_four_year_plan_MEFO 与 GER_four_year_plan_debt_crisis 时限 +365 天（未激活则 pending）。

说明：直接操作德国战争经济的重整进度、债务负担、财政储备与动员阶段，改变战时战争动员等级的起点。

### 2. “闪电”的挑战

开启：

- 已完成“铁血”；
- 已完成“但泽或战争”或已与波兰交战。

完成：

- 波兰投降；
- 法国投降；
- 365 天内完成，超时可重开。

奖励：“闪电”的祝福

- 如果 GER_Total_Mobilization 正在进行：add_days_remove +365 天；
- 如果尚未进行：设置 pending 标记，on_daily 检测到总动员激活时自动 +365 天。

### 3. “公海”的挑战

开启：

- 已完成“铁血”的挑战；
- 已完成国策“Z计划”（GER_Z_plan）；
- 不要求完成“闪电”，可独立开启；
- 不要求已与英国交战。

完成：

- 完成 Plan Z 第三阶段（has_tech = ger_tech_super_battleships_units）；
- 至少拥有 1 艘航母（has_navy_size = { size > 0 type = carrier archetype = ship_hull_carrier }）；
- 不要求英国投降或登陆伦敦。

奖励：“公海”的祝福

- 解锁隐藏科技 BH3_GER_Z_carrier_deck_tech；
- 启用特殊航母模块 GER_Z_special_carrier_deck：
  - carrier_size = 4（与英美后期航母甲板齐平）
  - carrier_surface_detection = 24
  - carrier_sub_detection = 12
  - anti_air_attack = 20
  - armor_value = 3
  - max_strength = 12
  - build_cost_ic = 1600
  - manpower = 500
  - 钢 1
  - 航速 -5%
- 奖励在登陆准备阶段发放，可直接用于海狮行动。

## 四、两条路线

### 4. “东方”的挑战（历史线）

开启：

- 已完成“闪电”；
- 已与苏联交战；
- 尚未开启“同盟”路线；
- 不要求完成“公海”。

完成：

- 在苏联投降前控制以下三座城市所在州：
  - 明斯克
  - 基辅
  - 斯摩棱斯克
- 或者苏联已投降（如果玩家推进极快，也视为完成）。

奖励：“东方”的祝福

- 将 GER_Mobilization_the_People 升级为常驻国家精神：
  - 消费品 -0.10
  - 工厂产能 +0.10
  - 船坞产能 +0.10
  - 生产效率上限 +0.10
- 立即 GER_War_mobilization_level +15（上限 100）；
- 刷新战争动员度 GUI 与工业修正。

设计理由：

- 任务在苏联战役中期完成，奖励直接用于继续打苏联，而不是等苏联投降后才发；
- 常驻动员人民 + 战争动员度，解决东线长期消耗战的经济问题；
- 不再依赖“苏联投降”这种结档条件。

### 5. “同盟”的挑战（先西后东线）

开启：

- 已完成“公海”；
- 已与英国交战；
- 尚未与苏联交战；
- 尚未开启“东方”路线；
- 尚未完成国策“巴巴罗萨计划”（GER_bbls）。

同盟路线启动时立即执行：

1. 清除英国本土防御修正：
   - 移除 IAR_ENG_homeland_last_defence；
   - 移除 ENG_desperate_defense_of_the_homeland；
   - 移除 ENG_home_guard_assistance_in_factories；
   - 移除 ENG_blackouts_idea；
   - 清除 ai_eng_homeland_defence_get、ENG_home_guard_established_flag 等相关 flag。
2. 清除美国本土防御修正：
   - 移除 USA_homeland_defense；
   - 如存在本土紧急防卫相关 flag，一并清除。
3. 暂停“元首”自动对苏国策：
   - 如 GER_bbls 正在 shine：deactivate_shine_on_focus = GER_bbls，并清除 GER_bbls_in_progress_flag；
   - 设置国家 flag BH3_TS_GER_pause_barbarossa；
   - on_daily 持续检查：如果 GER_bbls 再次进入 shine，立即取消并清除 flag；
   - 若事件链仍会重新触发，使用兼容补丁覆盖 events/GER_Reich_rises_again.txt，在 GER_bbls 分支加入 NOT = { has_country_flag = BH3_TS_GER_pause_barbarossa } 条件。
4. 暂停 CHI 对苏宣战国策：
   - 设置全局 flag BH3_TS_pause_chi_sov；
   - 兼容补丁覆盖 common/decisions/ai_chi.txt 中的 AI_CHI_united_front，在 available 中加入 NOT = { has_global_flag = BH3_TS_pause_chi_sov }；
   - 同时检查 CHI_Head_west 是否已由其他途径完成；如果已完成，同盟路线不可开启或需要先撤销该战争。

完成：

- 英国投降（ENG = { is_capitulated = yes }）；
- 法国已投降；
- 美国退出战争或投降：
  - NOT = { USA = { has_war_with = ROOT } }；
- 苏联仍未与德国交战。

奖励：“同盟”的祝福

- 总动员永续：
  - 只要 GER_Total_Mobilization 正在进行，on_monthly 自动 add_days_remove +365 天；
  - 不再自然到期；
- 取消到期惩罚：
  - 记录 BH3_TS_GER_tm_was_active；
  - 若因特殊原因提前结束，on_daily 反向抵消原 remove_effect 的消费品/工厂/船坞/效率惩罚；
- 如果总动员尚未激活，则永久保留“激活时自动延长”的标记。

设计理由：

- 先解决西方同盟后再对苏，玩家会把总动员带进苏联战役；
- 永续总动员在此时才有实际使用场景，而不是等打完苏联才生效；
- 美国退出战争条件避免要求登陆美国本土，保持任务可完成。

## 五、路线互斥规则

- “东方”和“同盟”只能开启一个：
  - 开启“东方”后，“同盟”决议隐藏；
  - 开启“同盟”后，“东方”决议隐藏；
- 路线标记：
  - BH3_TS_GER_route_east
  - BH3_TS_GER_route_west
- 如果玩家选错路线，可在调试模式下清除标记重新选择；正常游玩不提供切换。

## 六、实现结构

- 决议分类：BH3_TS_challenge_group
- 德国决议：
  - BH3_TS_GER_challenge_1..5
- 状态变量：
  - BH3_TS_GER_task
  - BH3_TS_GER_done_1..5
  - BH3_TS_GER_start_date
  - BH3_TS_GER_route_east / BH3_TS_GER_route_west
- on_daily 检查完成与 pending；
- 任务完成触发事件并授予祝福；
- 祝福：common/ideas/BH3_TS_blessings.txt；
- 特殊航母模块：common/units/equipment/modules/BH3_GER_Z_carrier_modules.txt；
- 隐藏科技：common/technologies/BH3_GER_Z_naval.txt；
- 本地化：BH3_TS_l_simp_chinese.yml / BH3_TS_l_english.yml。

## 七、与德国彩蛋的关系

- 德国彩蛋作为强度上限参考；
- 铁血、闪电、公海、东方、同盟的机制收益都接近彩蛋级别，但不再逐项复制数值；
- 只有无法用机制表达的部分才使用彩蛋数值切片兜底。

## 八、已确认的既有决策（已实现）

1. “东方”任务要求苏联投降前控制 206/193/209（明斯克/基辅/斯摩棱斯克一线）或苏联投降。
2. “同盟”任务要求美国退出战争（不与 GER 交战），而非美国投降。
3. 两条路线互斥，不能中途切换。
4. “东方”奖励中的战争动员度为 +15。
5. 任务链采用：铁血 → 闪电 / 公海（并行）→ 东方/同盟（二选一）。

以上决策已按 2026-12-12 版本实现；当前状态见 [BH3_真我刻印_进度.md](BH3_真我刻印_进度.md)。
