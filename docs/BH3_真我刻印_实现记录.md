# BH3 真我刻印 - 兼容层实现记录

日期：2026-12-12
状态：第一版实现（德国 5 任务），待游戏内验证

## 一、架构

【真我】刻印全部放在独立兼容层：

- 仓库路径：compat/BH3_TrueSelf
- 游戏安装路径：Documents/Paradox Interactive/Hearts of Iron IV/mod/BH3_TrueSelf
- 主 mod 不写入任何版本敏感的 帝国雄心 机制补丁

加载顺序（从先到后）：

1. 帝国雄心：拓展（德国重置）
2. BH3 主 mod
3. ER 相关 mod
4. BH3_TrueSelf 兼容层（必须最后）

## 二、已实现内容

### 德国 5 个任务

1. “铁血”的挑战：军备动员债务重组 + 军备动员阶段晋级
2. “闪电”的挑战：总动员 +365 天
3. “公海”的挑战：完成“铁血”后可独立开启，奖励特殊航母甲板模块
4. “东方”的挑战：历史线，动员人民常驻化 + 战争动员度
5. “同盟”的挑战：先西后东线，总动员永续 + 取消到期惩罚

### 文件

- common/decisions/categories/BH3_TS_categories.txt
- common/decisions/BH3_TS_germany_challenges.txt
- common/scripted_effects/BH3_TS_effects.txt
- common/scripted_triggers/BH3_TS_triggers.txt
- common/ideas/BH3_TS_blessings.txt
- common/on_actions/BH3_TS_on_actions.txt
- common/technologies/BH3_TS_naval.txt
- common/units/equipment/modules/BH3_TS_carrier_modules.txt
- events/BH3_TS_events.txt
- localisation/simp_chinese/BH3_TS_l_simp_chinese.yml
- localisation/english/BH3_TS_l_english.yml

### 兼容覆盖

- events/GER_Reich_rises_again.txt
  - GER_bbls 分支加入 BH3_TS_GER_pause_barbarossa 条件
  - 事件链无法自动点出巴巴罗萨计划
- common/decisions/ai_chi.txt
  - AI_CHI_united_front 加入 BH3_TS_pause_chi_sov 条件
  - 同盟路线开启后 CHI 不会自动对苏宣战

覆盖文件锁定到 帝国雄心 1.7.3；原 mod 更新后需要重新同步。

## 三、机制说明

### “铁血”

完成条件：

- GER_rearm_progress >= 40
- GER_debt_burden <= 30
- 陆军师 >= 80
- 军用工厂 >= 40

奖励：

- GER_debt_burden -20、GER_fiscal_reserve +100、GER_rearm_progress +10
- 刷新 GER_war_economy_update_industry
- GER_Imbalanced_arms_mobilization_1 -> _2 -> _3
- 梅福券/债务危机任务时限 +365 天（未激活时 pending）

### “闪电”

- 完成条件：365 天内 POL 与 FRA 投降（has_capitulated）
- 奖励：GER_Total_Mobilization 的 days_remove +365；未激活则启动时补

### “公海”

- 开启条件：完成“铁血” + 完成 GER_Z_plan；不要求“闪电”
- 完成条件：ger_tech_super_battleships_units + 至少 1 艘航母
- 奖励：解锁 BH3_TS_GER_Z_carrier_deck_tech，启用 GER_Z_special_carrier_deck

### “东方”

- 开启：完成“闪电” + 与苏联交战 + 未选“同盟”；不要求“公海”
- 完成：苏联投降前控制 206/193/209 或苏联 capitulated
- 奖励：常驻动员人民精神 + GER_War_mobilization_level +15

### “同盟”

- 开启：完成“公海” + 与英国交战 + 未与苏联交战 + 未完成 GER_bbls
- 启动清理：英美本土防御修正、GER_bbls 自动 shine、CHI 对苏自动宣战
- 完成：ENG/FRA capitulated + USA 不与 GER 交战 + SOV 不与 GER 交战
- 奖励：总动员永续 + 到期惩罚抵消

## 四、测试清单

1. 启动器启用 BH3_TrueSelf，放在 playset 最后。
2. 德国决议面板出现“真我·国家任务”。
3. 完成四年计划后，“铁血”可开启；完成条件达成后获得祝福。
4. “闪电”完成后总动员延长；若未启动，启动时自动补。
5. Z计划第三阶段 + 航母后，“公海”完成；设计器中能看到特殊甲板。
6. 对苏开战后“东方”可开启；完成三城后获得祝福。
7. 对英开战后“同盟”可开启；检查英美本土防御精神是否被移除、GER_bbls 是否不再自动 shine、CHI 是否不再自动对苏宣战。

## 五、已知限制

- on_daily 检查最多延迟一天。
- 兼容覆盖文件锁定 帝国雄心 1.7.3。
- 同盟路线要求美国退出战争，实际达成方式取决于和平会议/战争结果。
- 特殊甲板模块需要改装旧航母或新建航母才能使用；数值已与英美后期航母甲板拉平（载机/装甲/HP），并保留德国的高探测与防空特色。
- 尚未实现其余 7 国（CHI/PRC/ITA/JAP/SOV/USA/ENG）的任务。

## 六、PRC 第一版实现（2026-12-12）

已完成：
- PRC 5 任务：星火 / 经营 / 整风 / 决战 / 远征
- 核心圈 7 成员槽位由原政治线国策决定；每名成员3个专属阶段国策分别门控其自动链三段；玩家通过核心圈专属国策任命；免除任命通过决议重开任命国策
- 自动完成普通国策固定 35 天/项，不修改手动时间
- 政治线三阶段门控：PRC_zyzzjkdhy / PRC_mzddld / PRC_zheng_feng_yun_dong
- 决战坚守要点：622 敦煌、1041 成都、746 鄂尔多斯、1046 榆林、283 甘肃，至少 3 个持续 90 天
- 策反决议：transfer_units_fraction 转移 CHI 陆军
- 远征：空军/海军各 8 阶段、和平收回台湾、对德/意反法西斯战争；开启时完成1941年前海空科技，海军4阶段解锁自研超级舰船模块

文件：
- common/scripted_effects/PRC_TS_effects.txt
- common/decisions/PRC_TS_challenges.txt
- common/decisions/categories/PRC_TS_categories.txt
- common/scripted_triggers/PRC_TS_triggers.txt
- common/ideas/PRC_TS_blessings.txt
- localisation/simp_chinese/PRC_TS_l_simp_chinese.yml
- localisation/english/PRC_TS_l_english.yml

测试重点：
- PRC 决议分类是否出现；
- 核心圈槽位解锁和成员安排；
- 35 天自动完成是否生效；
- 内战坚守 90 天是否正确计数；
- 策反决议是否转移敌军；
- 台湾和平声索与海空建设是否可用。
- 国策筛选器是否出现 7 条核心圈成员线；自动链是否按各自国策树分支推进。
- 刘伯承链是否弹出军队路线事件，刘少奇链是否弹出土地路线事件。
- 远征开启时是否完成 1941 年前海空科技，海军 4 阶段是否解锁超级战舰模块。

