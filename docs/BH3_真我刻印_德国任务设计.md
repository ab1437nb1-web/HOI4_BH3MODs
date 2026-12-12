# 【真我】刻印：德国国家任务设计草案 v4（机制交互 + 公海）

日期：2026-12-12
状态：设计稿，待确认后实现
命名规范：任务统一为 “XX”的挑战；奖励统一为 “XX”的祝福

## 一、本次修改

1. 把德国真正的“军备动员债务机制”纳入“铁血”任务：
   - GER_rearm_progress（军备重整进度）
   - GER_debt_burden（债务负担）
   - GER_fiscal_reserve（财政储备）
   - GER_Imbalanced_arms_mobilization_1/2/3（军备动员阶段）
   - GER_war_economy_rearm_cycle（90 天军备循环）
2. 将海军奖励移入“Z计划”：
   - 删除旧“海狮”祝福中的海军数值/接收舰队效果
   - “Z计划”任务完成后解锁德国特殊航母模块
   - “海狮”作为 Z计划任务内的军事目标保留，不再单独占一个祝福
3. 调整后的 5 个任务：
   - 铁血（军备动员债务）
   - 闪电（总动员延长）
   - Z计划（特殊航母模块）
   - 东方（动员人民常驻）
   - 千年（总动员永续）

## 二、德国军备动员债务机制说明

参考实现：

- common/decisions/GER_war_economy_player_mechanic.txt
- common/scripted_effects/GER_war_economy_player_mechanic_effects.txt
- common/ideas/hlym_GER.txt（GER_Imbalanced_arms_mobilization_1/2/3）

机制要点：

- 四年计划完成后启动 90 天军备循环 GER_war_economy_rearm_cycle。
- 每个循环内可执行军备动员决议，消耗 GER_fiscal_reserve，增加 GER_rearm_progress，同时积累 GER_debt_burden。
- 循环结束时结算：
  - 按 rearm_progress 给工业/消费品/生产效率等加成；
  - 债务负担越高，进度收益越低、工业惩罚越高。
- 战时每 30 天按 rearm_progress 增加 GER_War_mobilization_level，并按 debt_burden 扣减。
- GER_Imbalanced_arms_mobilization_1/2/3 是军备动员阶段精神，阶段越高，装备成本越低，但消费品/工业惩罚也越大。

## 三、五个任务（修订版）

| # | 任务 | 完成目标 | 奖励机制 | 交互系统 |
|---|---|---|---|---|
| 1 | “铁血”的挑战 | 军备重整进度、低债务、扩军 | 债务重组 + 军备动员晋级 | GER_rearm_progress / GER_debt_burden / 军备动员阶段 |
| 2 | “闪电”的挑战 | 波、法投降 | 总动员 +365 天 | GER_Total_Mobilization |
| 3 | “公海”的挑战 | 完成 Z计划第三阶段并拥有航母，不要求登陆英国 | 解锁特殊航母模块 | GER_Plan_Z_phase_1/2/3 / 航母设计 |
| 4 | “东方”的挑战 | 苏联投降或三城 | 动员人民常驻化 | GER_Mobilization_the_People |
| 5 | “千年”的挑战 | 工业、领土、敌国投降 | 总动员永续 + 取消到期惩罚 | GER_Total_Mobilization |

## 四、任务详情

### 1. “铁血”的挑战

开启：

- 德国；
- 已完成国策“四年计划”，战争经济机制已初始化；
- 或 1937-01-01 后保底开启。

完成（满足全部）：

- GER_rearm_progress >= 40；
- GER_debt_burden <= 30；
- 陆军师 >= 80；
- 军用工厂 >= 40。

奖励：“铁血”的祝福

机制效果：

- 债务重组：
  - GER_debt_burden -20（最低 0）；
  - GER_fiscal_reserve +100（上限 500）；
  - GER_rearm_progress +10（上限 100）；
  - 调用 GER_war_economy_update_industry 刷新工业修正。
- 军备动员晋级：
  - 若持有 GER_Imbalanced_arms_mobilization_1，替换为 _2；
  - 若持有 _2，替换为 _3；
  - 若已是 _3，则改为额外降低 GER_debt_burden 10。
- 附带效果：
  - GER_four_year_plan_MEFO 与 GER_four_year_plan_debt_crisis 的任务时限 +365 天（如果正在进行；否则记录 pending，在下次激活时补上）。

实现要点：

- 用 check_variable 判断进度/债务；
- 用 clamp_variable 限制变量；
- 用 swap_ideas 升级军备动员阶段；
- 用 add_days_mission_timeout 延长任务；
- 如果机制尚未初始化（没完成四年计划），任务不可开启，避免空奖励。

设计理由：

- 德国早期真正的底层压力是军备融资、债务与动员阶段，而不是缺 10% 工厂；
- 完成后会直接改变战争动员等级的起点，并让玩家更敢继续扩军；
- 这是对“军备动员债务机制”的正面回应，而不是简单加数值。

### 2. “闪电”的挑战

开启：

- 已完成“铁血”；
- 已完成“但泽或战争”或已与波兰交战。

完成：

- 波兰投降；
- 法国投降；
- 从开启起 365 天内完成，超时可重开。

奖励：“闪电”的祝福

机制效果：

- 如果 GER_Total_Mobilization 正在进行：
  - add_days_remove +365 天；
- 如果尚未进行：
  - 设置 BH3_TS_GER_total_mob_extend_pending；
  - on_daily 检测到总动员激活时自动 +365 天并清除标记。

实现要点：

- has_decision = GER_Total_Mobilization；
- add_days_remove = { decision = GER_Total_Mobilization days = 365 }；
- 不直接给工业数值，奖励的是总动员覆盖时长。

设计理由：

- 法国战役后正是德国转入总体战的节点；
- 延长 365 天可覆盖巴巴罗萨早期，改变战争节奏。

### 3. “公海”的挑战

开启：

- 已完成“闪电”；
- 已完成国策“Z计划”（GER_Z_plan）；
- 不要求已与英国交战；海军建设本身可以在战前或战争初期完成。

完成（满足全部）：

- 完成 Plan Z 第三阶段：
  - has_tech = ger_tech_super_battleships_units（Z计划第三阶段奖励）；
- 已拥有至少 1 艘航母：
  - has_navy_size = { size > 0 type = carrier archetype = ship_hull_carrier }；
- 不再要求英国投降或登陆伦敦；任务在登陆准备阶段即可完成，奖励直接服务海狮行动。

奖励：“公海”的祝福

机制效果：

- 解锁德国特殊航母模块科技：
  - 隐藏科技 BH3_GER_Z_carrier_deck_tech；
  - 该科技 enable_equipment_modules = { GER_Z_special_carrier_deck }；
- 获得模块后，可在德国航母设计中使用特殊飞行甲板。

模块设计（草案）：

- 模块 ID：GER_Z_special_carrier_deck
- 分类：ship_deck_space（航母飞行甲板）
- 类型：capital_ship
- 属性：
  - carrier_size = 3（基础甲板为 2，相当于多一层载机容量）
  - carrier_surface_detection = 24
  - carrier_sub_detection = 12
  - anti_air_attack = 20
  - build_cost_ic = 2600
  - manpower = 800
  - 航速惩罚 -5%
- 设计定位：
  - 仿照英美后期航母的载机量与探测能力；
  - 不直接加国家修正，而是通过装备模块提高德国航母的单舰上限；
  - 只能由德国通过 Z计划任务解锁，保持国家特色。

实现要点：

- 新建 common/units/equipment/modules/BH3_GER_Z_carrier_modules.txt；
- 新建 common/technologies/BH3_GER_Z_naval.txt；
- 任务完成时 set_technology = { BH3_GER_Z_carrier_deck_tech = 1 }；
- 在本地化中写清模块名称、属性、来源；
- 旧“海狮”祝福已删除，不再给海军数值，也不再接收皇家海军；
- “海狮”不再是任务完成条件；公海任务在登陆准备阶段完成，模块用于后续海狮行动。

设计理由：

- 直接回应“把海军奖励移动到公海任务”；
- 任务完成不再要求登陆英国，而是完成 Z计划第三阶段并拥有航母；
- 奖励在登陆准备阶段发放，玩家可以带着特殊甲板模块去打海狮行动，而不是打下英国后才拿到；
- 德国原本航母弱势，特殊甲板模块能显著提高海军上限；
- 通过装备设计器使用，而不是发一堆海军百分比，更有“国家特色科技”的感觉。

### 4. “东方”的挑战

开启：

- 已完成“闪电”；
- 已与苏联交战。

完成：

- 苏联投降；
- 或控制莫斯科、列宁格勒、斯大林格勒并保持 30 天。

奖励：“东方”的祝福

机制效果：

- 将 GER_Mobilization_the_People 从“30 天重复决议”升级为常驻国家精神：
  - 消费品 -0.10
  - 工厂产能 +0.10
  - 船坞产能 +0.10
  - 生产效率上限 +0.10
- 不再需要政治点和 30 天冷却；
- 原决议仍可继续使用，但常驻精神已经覆盖基础收益。

实现要点：

- 添加永久 national spirit；
- 数值对应 4 次 GER_Mobilization_the_People；
- 如果觉得过强，可降为 2 次等效（0.05）。

设计理由：

- 击败苏联后德国进入总体战阶段，不应再靠反复点 30 天小决议；
- 奖励的是机制自动化，而不是再加一行数值。

### 5. “千年”的挑战

开启：

- 已完成“Z计划”和“东方”；
- 1943-01-01 之后。

完成：

- 工厂总数 >= 120；
- 控制巴黎、华沙、莫斯科、伦敦四座首都所在州；
- 至少 3 个主要敌国（ENG/SOV/USA/FRA）已投降。

奖励：“千年”的祝福

机制效果：

- 总动员永续：
  - 只要 GER_Total_Mobilization 正在进行，on_monthly 自动 add_days_remove +365 天；
  - 不再自然到期；
- 取消到期惩罚：
  - 记录 BH3_TS_GER_tm_was_active；
  - 若因特殊原因提前结束，on_daily 反向抵消原 remove_effect 的消费品/工厂/船坞/效率惩罚；
- 如果总动员尚未激活，则永久保留“激活时自动延长”的标记。

实现要点：

- has_decision = GER_Total_Mobilization + on_monthly 续期；
- was_active 变量检测结束状态，只反向抵消一次；
- 与“闪电”的 +365 天形成递进。

设计理由：

- “千年帝国”的终局奖励应该是“再也不需要担心总动员到期”；
- 这是对德国核心机制的终极改写。

## 五、与德国彩蛋的关系

- 德国彩蛋仍作为强度上限参考，但本版不逐项复制其数值；
- 军备动员债务重组、总动员永续、特殊航母模块、动员人民常驻，都是机制层面的高强度奖励；
- 如果机制无法表达的部分需要数值，才用彩蛋数值的切片兜底。

## 六、需要确认

1. “铁血”是否用 GER_rearm_progress >= 40、GER_debt_burden <= 30 作为完成条件？
2. 特殊航母模块的属性是否接受？是否需要额外增加“舰载机容量/航空攻击”类修正？
3. 原“海狮”祝福删除，公海任务不再要求登陆英国，是否接受？
4. 任务链是否保持：铁血 → 闪电 → Z计划/东方 → 千年？

确认后开始实现通用框架与德国 5 个任务。
