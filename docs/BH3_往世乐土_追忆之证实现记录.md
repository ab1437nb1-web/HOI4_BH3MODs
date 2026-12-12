# 往事乐土 · 追忆之证实现记录

> 记录已经写入 mod 的追忆之证机制，与《BH3_往世乐土_实现记录.md》《BH3_往世乐土_12系刻印参考.md》配套。
> 最新：2026-12-06（第一批：4★）

---

## 1. 通用机制

| 项 | 内容 |
|---|---|
| 槽位 | 2 个：**槽一 = 1★/2★/3★**；**槽二 = 4★/5★** |
| 装备方式 | 决议面板「追忆之证」分类：装备对应追忆之证 / 卸下槽一 / 卸下槽二 |
| 装备变量 | BH3_ER_sigil_1（槽一）、BH3_ER_sigil_2（槽二）、BH3_ER_sigil_tmp（装备临时值） |
| 充能 | BH3_ER_sigil_charge，0~600；局内每日 +20（战时）/+5（和平），仅槽二有 4★/5★ 时累积 |
| 主动技能 | 槽二 4★/5★ 专属：充能 ≥600 且冷却结束时可点「释放追忆之证技能」，获得 10 天强化，冷却 30 天 |
| 冷却 | BH3_ER_sigil_cd（天），释放后设为 30，每日 -1 |
| 每局重置 | BH3_ER_sigil_run_reset：清空充能与冷却，不重置已装备的追忆之证 |
| 升级系统 | 按当前决定**不引入刻印升级系统**，因此 4★ 不再附带“刻印初始等级 +1”的近似效果 |

### 1.1 文件位置

| 文件 | 内容 |
|---|---|
| common/ideas/BH3_ER_sigil_ideas.txt | 4★ 主动技能 idea（BH3_ER_sigil_a_1~12，10 天限时） |
| common/scripted_effects/BH3_ER_sigil_effects.txt | 初始化、装备/卸下、每日充能、主动技能释放 |
| common/decisions/BH3_ER_sigil_decisions.txt | 装备/卸下/释放技能决议 |
| common/decisions/categories/BH3_ER_categories.txt | BH3_ER_sigil_group 分类 |
| common/dynamic_modifiers/BH3_ER_sigil_modifiers.txt | 追忆之证专用州定向动态修正（沉金如梦等） |
| common/operations/BH3_ER_sigil_operations.txt | 追忆之证特殊间谍行动（空，如一树娑罗） |
| common/scripted_effects/BH3_ER_floor_effects.txt | BH3_ER_init_run 中调用 sigil 初始化与每局重置 |
| common/on_actions/BH3_ER_on_actions.txt | on_daily 调用 BH3_ER_sigil_daily |

## 2. 第一批：4★ 追忆之证（12 件）

| ID | 名称 | 稀有度 | 系列 | 被动 | 主动技能（600 充能，10 天） |
|---|---|---|---|---|---|
| 1 | 无限之理 | 4★ | 无限 | 无 | production_lack_of_resource_penalty_factor -100%（10 天） |
| 2 | 其将铭记 | 4★ | 救世 | 无 | 对所有敌方单位造成 50% 伤害（BH3_UD mode 4，组织/兵力各 50%） |
| 3 | 爱憎无束 | 4★ | 戒律 | 无 | 稳定度/战争支持度低于 100% 时强制拉满 100%，持续 30 天 |
| 4 | 沉金如梦 | 4★ | 黄金 | 无 | 地图选择目标州（state_target）：我方地区攻/防/突破 +15%/+15%/+10%，敌方同州 -15%/-15%/-10%（PP<1000 或和平移除） |
| 5 | 坠入往昔的流光 | 4★ | 螺旋 | 无 | 发放 1 张随机科技的 2 年超前研究卡（add_tech_bonus，ahead_reduction=2） |
| 6 | 故友的遗赠 | 4★ | 鏖灭 | 无 | 10 天核心领土攻/防 +50%，并一次性 -25 稳定度；流亡时改为攻/防 +50% 且不扣稳定度 |
| 7 | 空，如一树娑罗 | 4★ | 天慧 | 无 | 民族精神记录特殊行动可用次数；每次释放 +1 次，行动消耗 1 次；目标每州 -1 基建/-1 民工/-1 军工，需目标情报网 >50% |
| 8 | 月见绯 | 4★ | 刹那 | 无 | BH3_UD 对敌方全体 30% 伤害；敌方陆军速度 -90%（10 天） |
| 9 | 长天，易望难及 | 4★ | 旭光 | 无（不引入升级系统） | army_attack_factor +25% |
| 10 | 孤月难明的空 | 4★ | 繁星 | 无（不引入升级系统） | army_attack_factor +20%，army_defence_factor +10% |
| 11 | 「故乡」 | 4★ | 浮生 | 无（不引入升级系统） | army_defence_factor +30%，army_attack_factor +20% |
| 12 | 一梦方醒 | 4★ | 空梦 | 无（不引入升级系统） | army_attack_factor +20% |

### 2.1 逐件记录

#### 1. 无限之理（4★ · 无限）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 主动 idea | BH3_ER_sigil_a_1 |
| 主动效果 | production_lack_of_resource_penalty_factor -100% |
| 持续时间 | 10 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 充能方式 | 随时间充能：战时 +20/天，和平 +5/天 |
| 备注 | 无限系列为资源体系，故主动改为“生产资源惩罚 -100%”，契合其刻印的资源相关效果 |

#### 2. 其将铭记（4★ · 救世）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 充能方式 | 触发必杀技（BH3_ER_dlv_ult）时 +200 充能；独立 30 天充能冷却（BH3_ER_sigil_charge_cd_2），不受刹那「雨四光」刷新必杀技决议冷却影响 |
| 主动效果 | 调用 BH3_UD：mode 4（所有敌方陆/海单位），org_damage 50%、str_damage 50% |
| 持续时间 | 即时（无 10 天 idea） |
| 充能消耗 | 600 |
| 冷却 | 30 天（BH3_ER_sigil_cd） |
| 备注 | 「对所有敌方单位造成 50% 伤害」按 BH3_UD 可用范围取陆+海；不覆盖空军 |

#### 3. 爱憎无束（4★ · 戒律）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 充能方式 | 仅在战时随时间充能：+20/天（和平不充能） |
| 主动效果 | 若稳定度和/或战争支持度低于 100%，强制修正为 100%；持续 30 天，每日检查维持 |
| 实现变量 | BH3_ER_sigil3_force_days（剩余天数） |
| 持续时间 | 30 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 无 active idea，直接使用 set_stability=100 / set_war_support=100 |

#### 4. 沉金如梦（4★ · 黄金）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 充能方式 | 每天 +10；政治点 >1000 时再 +10（合计 +20/天） |
| 主动效果 | 通过地图目标选择决议选择一个州（state_target / on_map_mode=map_only，参考神之键伊甸之星/犹大的誓约写法），添加州定向动态修正：<br>· BH3_ER_sigil4_our：我方在该州 army_attack_factor +15%、army_defence_factor +15%、breakthrough_factor +10%<br>· BH3_ER_sigil4_enemy：该州所有者在该州 army_attack_factor -15%、army_defence_factor -15%、breakthrough_factor -10%（若该州为我方/盟友所有，则不添加此减成） |
| 使用条件 | 战争状态、政治点 ≥1000；目标州可为：我方/盟友所有、我方控制、或交战敌方控制的州 |
| 维持条件 | 政治点 ≥1000 且处于战争；每日检查，不满足则移除两修正 |
| 实现变量 | BH3_ER_sigil4_active |
| 持续时间 | 持续至政治点 <1000 或和平 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 使用 add_dynamic_modifier 的州作用域 + scope=国家 tag（参考帝国雄心拓展的“带 tag 地区修正”写法）；不占用 10 天 idea |

#### 5. 坠入往昔的流光（4★ · 螺旋）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 充能方式 | 和平 +20/天，战时 +5/天 |
| 主动效果 | 随机选择 1 个科技类别，发放 1 张“2 年超前研究卡”：add_tech_bonus = { name = BH3_ER_sigil5_card bonus = 1.0 ahead_reduction = 2 uses = 1 category = <随机类别> } |
| 持续时间 | 即时（研究卡保留至使用） |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 随机类别池：工业/步兵/炮兵/轻中重坦/轻中重空/海军/驱逐/巡洋/潜艇/电子/建筑/挖掘/计算/雷达/火箭/反坦/防空/支援/后勤等 24 类 |

#### 6. 故友的遗赠（4★ · 鏖灭）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 充能方式 | 战时 +20/天；投降度 >25% 额外 +10；>50% 再额外 +10；政府流亡时额外 +20 |
| 主动效果（常规） | 10 天 BH3_ER_sigil6_core：army_core_attack_factor +50%、army_core_defence_factor +50%；释放时一次性 add_stability -25 |
| 主动效果（流亡） | 10 天 BH3_ER_sigil6_exile：army_attack_factor +50%、army_defence_factor +50%；不扣稳定度 |
| 持续时间 | 10 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 投降度使用 surrender_progress 判断；流亡使用 is_government_in_exile |

#### 7. 空，如一树娑罗（4★ · 天慧）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 充能方式 | 需已建立情报机构；每天 +10，每完成 1 级情报机构升级额外 +1（满级 +40/天） |
| 主动效果 | 增加 1 次特殊行动可用次数：添加/刷新民族精神 BH3_ER_sigil7_spirit，BH3_ER_sigil7_uses +1；行动「废墟回响」消耗 1 次 |
| 间谍行动条件 | 有民族精神且 BH3_ER_sigil7_uses > 0；目标情报网强度 >50%（network_strength = 50） |
| 间谍行动效果 | 目标国家每个州移除 1 级基建、1 个民用工厂、1 个军用工厂 |
| 持续时间 | 次数持续到本局结束（每局重置）；行动启动时消耗 1 次，次数归零时移除民族精神 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 行动消耗 1 名特工，60 天；成功移除建筑；大成功重复一次移除 |

#### 8. 月见绯（4★ · 刹那）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 充能方式 | 触发极限闪避（BH3_ER_setsuna_dodge）时 +120；独立 18 天充能冷却（BH3_ER_sigil_charge_cd_8），不随时间充能 |
| 主动效果 | 调用 BH3_UD（mode 4，敌方陆/海）：org_damage 30%、str_damage 30%；并对每个交战国添加 10 天 BH3_ER_sigil8_slow（army_speed_factor -90%） |
| 持续时间 | 伤害即时；减速 10 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 极限闪避钩子：BH3_ER_sigil_on_dodge，在 BH3_ER_setsuna_dodge 开头调用 |

#### 9. 长天，易望难及（4★ · 旭光）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 主动 idea | BH3_ER_sigil_a_9 |
| 主动效果 | army_attack_factor +25% |
| 持续时间 | 10 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 原作生命流失/召唤物/时空锁定等无法直接映射，按 HOI4 国家修正近似 |

#### 10. 孤月难明的空（4★ · 繁星）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 主动 idea | BH3_ER_sigil_a_10 |
| 主动效果 | army_attack_factor +20%，army_defence_factor +10% |
| 持续时间 | 10 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 原作生命流失/召唤物/时空锁定等无法直接映射，按 HOI4 国家修正近似 |

#### 11. 「故乡」（4★ · 浮生）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 主动 idea | BH3_ER_sigil_a_11 |
| 主动效果 | army_defence_factor +30%，army_attack_factor +20% |
| 持续时间 | 10 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 原作生命流失/召唤物/时空锁定等无法直接映射，按 HOI4 国家修正近似 |

#### 12. 一梦方醒（4★ · 空梦）

| 项 | 内容 |
|---|---|
| 装备槽位 | 槽二 |
| 主动 idea | BH3_ER_sigil_a_12 |
| 主动效果 | army_attack_factor +20% |
| 持续时间 | 10 天 |
| 充能消耗 | 600 |
| 冷却 | 30 天 |
| 备注 | 原作生命流失/召唤物/时空锁定等无法直接映射，按 HOI4 国家修正近似 |

## 3. 暂缓制作

| 名称 | 稀有度 | 系列 | 原因 |
|---|---|---|---|
| 荆棘花冠 | **5★**（游戏内唯一 5★，此前误记为 4★） | 真我 | 真我刻印相关，暂缓 |
| 《因你而在的故事》 | 4★ | 真我 | 真我刻印相关，暂缓 |
| 水晶蔷薇 | 2★ | 真我 | 真我刻印相关，暂缓；属下一批 2★ 批次 |

## 4. 后续批次计划

| 批次 | 内容 | 槽位 | 需要扩展的机制 |
|---|---|---|---|
| 第二批 | 3★ 12 件 | 槽一 | 核心条件放宽 / 对应系列出现权重提升（无升级系统） |
| 第三批 | 2★ 13 件（含水晶蔷薇） | 槽一 | 抽卡/传送锚点权重按系列加权 |
| 第四批 | 1★ 6 件 | 槽一 | 国家级通用 modifier |
| 暂缓 | 荆棘花冠（5★） | 槽二 | 真我专属机制 |

## 5. 已知限制

- 4★ 主动技能使用国家级 10 天 modifier，无法还原原作的“生命流失/召唤物/时空锁定/全场伤害”等战斗内效果
- 2 槽装备通过决议面板操作，尚未接入 ER 主界面的独立追忆之证 UI
- 充能来源目前统一为每日累积（战时 20/和平 5），原作每个 4★ 的差异化充能方式尚未实现

### 2026-12-06 追忆之证逐件调整：1 无限之理

- 充能：延续随时间充能的设计（战时 +20/天，和平 +5/天）
- 主动效果由 army_defence_factor +20% / army_org_factor +10% 改为 **production_lack_of_resource_penalty_factor -100%（10 天）**
- idea：BH3_ER_sigil_a_1

### 2026-12-06 追忆之证逐件调整：2 其将铭记

- 充能：触发必杀技（BH3_ER_dlv_ult）时 +200；独立 30 天充能冷却 BH3_ER_sigil_charge_cd_2，不受刹那「雨四光」清必杀技决议冷却影响
- 主动效果：调用 BH3_UD，mode 4（陆+海），org_damage 50% / str_damage 50%，对所有敌方单位造成 50% 伤害
- 移除原 active idea BH3_ER_sigil_a_2（不再按 10 天 idea 处理）
- 必杀技钩子：BH3_ER_sigil_on_ult，在 BH3_ER_dlv_ult 末尾调用

### 2026-12-06 追忆之证逐件调整：3 爱憎无束

- 充能：仅在战时 +20/天，和平不充能
- 主动效果：若稳定度/战争支持度低于 100%，强制修正为 100%，持续 30 天
  - 使用 BH3_ER_sigil3_force_days 记录剩余天数，每日强制维持
  - 立即在释放时拉满一次，之后每日补充
- 移除 active idea BH3_ER_sigil_a_3

### 2026-12-06 追忆之证逐件调整：4 沉金如梦

- 充能：每天 +10；政治点 >1000 时每天额外 +10
- 主动：战时在随机敌方州添加两个州定向动态修正
  - BH3_ER_sigil4_our（scope = 我方）：地区攻/防/突破 +15%/+15%/+10%
  - BH3_ER_sigil4_enemy（scope = 该州所有者）：地区攻/防/突破 -15%/-15%/-10%
- 维持：每日检查，政治点 <1000 或和平则从所有州移除并置 BH3_ER_sigil4_active = 0
- 移除 active idea BH3_ER_sigil_a_4

### 2026-12-06 追忆之证逐件调整：4 沉金如梦（改地图选点）

- 改为与神之键【伊甸之星】/【犹大的誓约】相同的交互：决议带 state_target = yes 与 on_map_mode = map_only，点击后在地图上选择目标州
- 通用“释放追忆之证技能”决议对 4 号隐藏，避免随机释放
- 新增 BH3_ER_sigil4_select 决议：
  - 可见：乐土局内、槽二为 4、充能 ≥600、冷却 0
  - 可用：战时、政治点 ≥1000
  - 目标限制：非我方所有，且由我方控制或由交战敌方控制
  - 效果：在所选州添加 BH3_ER_sigil4_our（scope=ROOT）与 BH3_ER_sigil4_enemy（scope=该州所有者），消耗 600 充能并进入 30 天冷却
- 不再随机选择州

### 2026-12-06 追忆之证逐件调整：5 坠入往昔的流光

- 充能：和平 +20/天，战时 +5/天（与无限相反）
- 主动：随机科技类别发放 1 张 2 年超前研究卡（ahead_reduction = 2，uses = 1，bonus = 100%）
- 移除 active idea BH3_ER_sigil_a_5
- 研究卡名称 loc：BH3_ER_sigil5_card

### 2026-12-06 追忆之证逐件调整：4 沉金如梦（可选目标扩展）

- 目标州新增“我方及盟友所有”的地区，用于防御需求
- 若目标州为我方/盟友所有，只添加我方地区攻防加成，不添加敌方减成
- 目标限制改为：我方所有 / 盟友所有 / 我方控制 / 交战敌方控制

### 2026-12-06 追忆之证逐件调整：6 故友的遗赠

- 充能：战时 +20/天；surrender_progress >25% +10；>50% +10；is_government_in_exile +20
- 主动（常规）：add_timed_idea BH3_ER_sigil6_core（核心领土攻/防 +50%，10 天）+ add_stability -25
- 主动（流亡）：add_timed_idea BH3_ER_sigil6_exile（攻/防 +50%，10 天），不扣稳定度
- 移除 active idea BH3_ER_sigil_a_6

### 2026-12-06 追忆之证逐件调整：7 空，如一树娑罗

- 充能：has_intelligence_agency 时才充能；基础 +10/天；agency_upgrade_number 每 1 级 +1，最多 +30（满级合计 +40/天）
- 主动：释放后设置 BH3_ER_sigil7_unlocked，解锁特殊间谍行动 BH3_ER_sigil7_operation
- 行动：network_strength = 50；outcome_execute 对 FROM（目标国）every_owned_state 执行 remove_building：
  - infrastructure -1
  - industrial_complex（民工）-1
  - arms_factory（军工）-1
- 移除 active idea BH3_ER_sigil_a_7；新增 common/operations/BH3_ER_sigil_operations.txt 与对应本地化

### 2026-12-06 追忆之证逐件调整：7 次数化与 8 月见绯

- 7 空，如一树娑罗：
  - 特殊行动改为民族精神 BH3_ER_sigil7_spirit 记录可用次数（BH3_ER_sigil7_uses）
  - 每次释放主动技能 +1 次；行动 visible/available 要求次数 >0
  - 行动 on_start 消耗 1 次，归零时移除民族精神
- 8 月见绯：
  - 充能：极限闪避触发 +120，独立 18 天充能冷却；不随时间充能
  - 主动：BH3_UD 对敌全体 30% 伤害；每个交战国获得 10 天 army_speed_factor -90%
  - 新增 BH3_ER_sigil8_slow；移除 a_8；新增 BH3_ER_sigil_on_dodge 并在 setsuna dodge 中调用


## 2026-12-12 暂时隐藏追忆之证系统

因【真我】刻印开发优先，追忆之证系统暂时隐藏：

- common/decisions/BH3_ER_signet_decisions.txt 中追忆之证决议块（从 [BH3_SIGIL_HIDDEN_BEGIN] 到 [BH3_SIGIL_HIDDEN_END]）已全部注释；
- common/on_actions/BH3_ER_on_actions.txt 中 BH3_ER_sigil_daily = yes 已注释（标记 [BH3_SIGIL_HIDDEN]）；
- 装备/主动技能/沉金如梦选点决议不再出现在游戏中；
- common/scripted_effects/BH3_ER_sigil_effects.txt、ideas、dynamic_modifiers、operations、loc 文件保留，便于恢复。

恢复方式：

1. 删除决议块内每行行首的 #（保留 BEGIN/END 标记以便定位）；
2. 取消 [BH3_SIGIL_HIDDEN] 行的注释；
3. 重新加载游戏验证决议分类。

参考内容：帝国雄心·拓展 mod（3672464695）的文本内容已拷贝到 reference/帝国雄心拓展_3672464695/，8 个可游玩国家为 CHI / PRC / GER / ITA / JAP / SOV / USA / ENG，详见 docs/帝国雄心拓展_内容参考说明.md。
