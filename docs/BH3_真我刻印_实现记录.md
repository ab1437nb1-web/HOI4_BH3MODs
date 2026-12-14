# BH3 真我刻印 - 兼容层实现记录

日期：2026-12-12
状态：德国 5 任务第一版；PRC 任务链已于 2026-12-14 做核心圈重排与断点修复，待游戏内验证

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
- 尚未实现其余 6 国（CHI/ITA/JAP/SOV/USA/ENG）的任务。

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



## 七、PRC 核心圈重排与断点修复（2026-12-14）

依据用户标注截图（32 个国策为当前条件下开启核心圈的最少前置）重排核心圈成员链，并修复上一版断点：

- 新增 `PRC_TS_core_circle_prereqs`（31 项）与 `PRC_TS_core_circle_minimum`（32 项）脚本触发器；`PRC_TS_task_1` 的开启条件改为前 31 项，槽位只在 32 项全部完成后计入。
- 7 条 `PRC_TS_auto_1..7` 按新的 32 项最少前置重新分工；各成员链的第 1 阶段包含其前置份额，之后接原分支（详见设计稿 §5）。
- 移除 `PRC_TS_daily` 对已删除的 `PRC_TS_circle_stage_1/2/3` 的引用，改为 7 名成员各自独立计时；21 个成员阶段国策完成时将其计时器重置为 35 天。
- 周恩来阶段 2 接政治线：`PRC_mzddld → PRC_sjlymdl → PRC_lcjgmdz → PRC_gzwmdxx → PRC_zdddzf → PRC_zheng_feng_yun_dong`，日期门槛和“整风”任务激活条件保留；阶段 3 接 `PRC_dlswtdrgjy`。
- 免除决议改调用实际存在的 `PRC_TS_do_remove_1..7`；5 处周恩来图标（4 个国策 + 1 个免除决议）恢复引用已定义的 `GFX_PRC_ICF_appoint_zhou_enlai`。
- 恢复刘伯承阶段 3 结束后的 `PRC_TS.2` 军队路线事件（三个选项与原前置补齐逻辑不变）；彭德怀线移除与“世事难料……”互斥的 `PRC_chi_jiu_kang_zhan`。
- 整风任务改为：到 1941.6.1 未完成即失败/90 天冷却/可重试；第一次失败写持久标记 `PRC_TS_task3_retry`，重试不再受 1941.6.1 限制。整风任务即使尚未开始，只要“经营”已完成，到 1941.6.1 也会进入失败与 90 天重试流程。
- 新增 `PRC_TS_holds_3_key_states`（5 个要点州任意 3 个的 10 种组合），同时用于 90 天计数和“策反地方部队”的可用条件；该决议不再读取已冻结的 `PRC_TS_hold_days`（`hold_days` 仍只作 90 天连续计数用）。
- “决战”自动开始补 `date > 1941.6.1`；`PRC_TS_fail_3` 仅在整风国策未完成时触发。
- 同步 7 条成员链的 `search_filters` 与锁定 flag（含新分配的 32 个前置国策和周后续政治线国策）。


## 八、核心圈七列排版与 70 天自动专属国策（2026-12-14）

参考 `3800850717` 的核心圈专区排版与后台推进思路：

- 核心圈专区移到主树最右侧：新增 `PRC_TS_circle_root`（x=58,y=8，32 项最少前置完成后由 daily 自动完成）；7 个成员任命国策改为以根国策为前置；七列 x=52..64（步长 2），y=10 任命、y=11/12/13 阶段 1/2/3，对应周恩来、刘伯承、朱德、彭德怀、刘少奇、邓小平、陈云。
- 21 个成员阶段国策改为 `cost=10`（70 天）且 `available = { always = no }`，不能手动点击。任命时重置 70 天计时；阶段解锁条件仍为任务 1/2/3 的 `PRC_TS_stage_unlocked_1/2/3`，未解锁时不倒数。`PRC_TS_daily` 按成员独立倒数 `PRC_TS_stage_timer_1..7`，到期 `complete_national_focus` 自动完成并重置。
- 新增 `common/ideas/PRC_TS_circle_ideas.txt` 与 21 条中英文名称：`BH3_TS_PRC_circle_<成员>_1..3`。21 个阶段国策完成后逐级 `add_ideas` / `swap_ideas`，7 名成员各自只有一档可见的核心圈精神；各段同时保留普通国策链计时器重置为 35 天。
- 21 个阶段国策图标换成参考 mod 同款 `GFX_PRC_ICF_zhou_1` 等（21 个 sprite，指向 3672464695 的现有纹理）；根国策、任命国策沿用已有核心圈图标。
- 同步 `PRC_TS_init`、任命/免除效果及 daily 旧存档兜底变量；相应文档更新至设计稿 v9。
