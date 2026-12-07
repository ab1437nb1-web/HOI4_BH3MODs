# BH3 Modifier Test — 受伤倍率最小测试

目的：实测 HOI4 是否接受

    str_damage_multiplier = -1.0
    org_damage_multiplier = -1.0

即「部队完全不损失兵力与组织度」。这是【浮生】「战士的回忆」无敌效果的关键前提。

## 一、这个 mod 里有什么

| 内容 | 说明 |
|---|---|
| 5 个国家精神（ideas） | -100% / -50% / 仅兵力 -100% / 仅组织度 -100% / +100%（对照） |
| 6 个决议（decisions） | 分别添加上面 5 个精神 + 一键全部移除 |
| 中英文本地化 | 精神与决议的 tooltip |

精神列表：

| 精神 ID | 效果 |
|---|---|
| BH3_test_immune | str -1.0 / org -1.0 |
| BH3_test_half | str -0.5 / org -0.5 |
| BH3_test_str_only | str -1.0 |
| BH3_test_org_only | org -1.0 |
| BH3_test_double | str +1.0 / org +1.0（对照） |

## 二、启用

1. 文件夹已放在：文档/Paradox Interactive/Hearts of Iron IV/mod/BH3_modtest
2. 启动器 → 模组 → 勾选「BH3 Modifier Test - Damage Taken」
3. 新开一局（任意国家都行，推荐德国，方便立刻打波兰）

如果启动器没显示，用启动参数：-mod=mod/BH3_modtest

## 三、测试步骤（按顺序，每步记录）

### 步骤 1：确认 modifier 被游戏识别

1. 控制台输入：add_ideas BH3_test_immune
2. 打开国家精神面板，悬停「TEST: Damage Taken -100%」
3. 看 tooltip 里是否出现两行：
   - Organization Damage Taken: -100.0%
   - Strength Damage Taken: -100.0%

判定 A：两行都出现 → 词条被识别，继续步骤 2。
判定 B：没有出现或显示 0 → 该 modifier 在 ideas 里无效，测试直接结束，记录结论。

### 步骤 2：实战验证

1. 德国对波兰开战，挑一个双方都有 2~3 个师的省，进攻或防守 12~24 小时
2. 记录：我方师的组织度数值变化、兵力（strength）数值变化
3. 对照组：remove_ideas BH3_test_immune，同样打 12~24 小时，再记录一次

判定 A：完全免疫 → 数值纹丝不动，且敌方一样打不动你。
判定 B：只免疫一半（组织度不掉、兵力照掉，或反过来）→ 说明某个 modifier 被忽略。
判定 C：完全无效 → 数值正常下降，说明引擎钳制或忽略 -1.0。
判定 D：变成回血或异常 → 说明 -1.0 被当成乘数反转，属于危险写法。

### 步骤 3：符号方向对照

1. 换 add_ideas BH3_test_double（+100%）
2. 同样打一仗

若这时掉血明显变快 → 符号方向确认（负数=减伤）。
若没变化 → 说明这组 modifier 在 ideas 里整体失效，步骤 1 的判定要改成 B。

### 步骤 4：单变量定位

分别测 BH3_test_str_only 与 BH3_test_org_only，确认两个 modifier 各自的归属（兵力/组织度），避免把两者混为一谈。

### 步骤 5：查日志

打完一仗后看：

    Documents/Paradox Interactive/Hearts of Iron IV/logs/error.log

搜索 str_damage_multiplier / org_damage_multiplier / unknown modifier，若有报错直接贴出来。

## 四、记录模板

| 测试 | tooltip 显示 | 组织度变化 | 兵力变化 | 结论 |
|---|---|---|---|---|
| BH3_test_immune | | | | |
| BH3_test_half | | | | |
| BH3_test_str_only | | | | |
| BH3_test_org_only | | | | |
| BH3_test_double | | | | |

## 五、已知边界（写测试前就确定的部分）

- 这些 modifier 是国家级 的，不能只作用于某个师。
- 它们只影响常规陆战伤害；CAS 伤害走 cas_damage_reduction，脚本 damage_units 直接改 org/str，理论上都不吃这两个倍率（需要另做测试确认）。
- -1.0 是否被引擎 clamp、-2.0 会怎样，官方文档没写，只能靠本测试确认。


---

## 六、v2：指挥官技能测试（2026-11-25 追加）

第一轮结论：**在国家精神（ideas）里这两个 modifier 会显示但没有实战效果**。
所以把它们搬到原版真正使用它们的地方——指挥官技能的 unit_modifiers 里。

新增 5 个技能（都在 common/abilities/BH3_modtest_abilities.txt）：

| 技能 ID | 效果 | 时长 |
|---|---|---|
| BH3_test_ability_immune | str -1.0 / org -1.0 | 168 小时 |
| BH3_test_ability_half | str -0.5 / org -0.5 | 168 小时 |
| BH3_test_ability_str_only | str -1.0 | 168 小时 |
| BH3_test_ability_org_only | org -1.0 | 168 小时 |
| BH3_test_ability_double | str +1.0 / org +1.0 | 168 小时 |

### 测试步骤

1. 新开一局德国（或读取已有存档，只要技能没变）。
2. 把 2~3 个师编给一个有指挥权的将领（ Corps Commander 即可，技能在将领面板下方那一排按钮里）。
3. 对荷兰/波兰进攻，开打后**暂停**，点「测试技能：受伤 -100%」（cost 0，立刻可用）。
4. 观察 168 小时内：我方师的组织度、兵力是否变化；敌方是否打不动你。
5. 对照：
   - 同一场战斗，等技能过期后再看一次；
   - 或换 BH3_test_ability_double（+100%），看掉血是否明显变快（验证符号）；
   - 或分别用 str_only / org_only 定位两个 modifier 各自管什么。

### 判定

| 现象 | 结论 |
|---|---|
| 技能生效期间组织度/兵力完全不动 | **unit_modifiers 里 -1.0 有效** → 浮生可用“能力版无敌” |
| 只一项不动 | 只有部分 modifier 在 unit_modifiers 里被接受 |
| 完全没变化 | unit_modifiers 也不接受 -1.0（或被钳制），改用 org_loss_at_low_org_factor 方案 |
| 掉血变快/异常 | 符号被反转，禁止使用 |

### 注意

- 技能按钮若没出现：确认将领是 Corps Commander（不是 Army Group 司令），并检查 error.log 里有没有 ability 相关报错。
- 技能是“作用于该将领麾下部队”，所以必须让被测师归属该将领。
- ideas 里的那 5 个精神仍然保留，作为“国家级无效”的对照证据。


---

## 七、v3：门槛与冷却（2026-11-25 追加）

第二轮结论：**指挥官技能的 unit_modifiers 里 -1.0 有效**，能实现“锁血”。

真实实现还需要两个能力：**只在持有刻印时出现**、**限制使用频率**。新增 1 个技能验证：

| 技能 ID | 门槛 | 时长 | 冷却 | 效果 |
|---|---|---|---|---|
| BH3_test_ability_gated | OWNER 持有 BH3_test_immune 才出现 | 24h | 168h | str/org 各 -0.8 |

### 步骤

1. 不添加任何精神时，选中将领：**不应看到**「测试技能：门槛 -80%」。
2. 控制台 add_ideas BH3_test_immune 后再看将领：**应出现**该技能按钮。
3. 点一次：24 小时内减伤 80%；按钮随后进入 168 小时冷却（灰掉/倒计时）。
4. 若第 1 步就能看到 —— 说明 allowed 门槛写法不对，需要改成 has_ability + 特质解锁的路线。

### 这一步验证的三件事

- allowed = { OWNER = { has_idea = ... } } 能否动态控制技能的出现；
- duration 是否以小时为单位（24 = 1 天）；
- cooldown 是否以小时为单位（168 = 7 天），以及冷却期间按钮不可点。


## v4（2026-11-25）：统一额外伤害接口 unit_damage 验证

新增内容：
- common/scripted_effects/BH3_test_unit_damage.txt：与主 mod 相同的 BH3_UD 接口（BH3_UD_begin / BH3_UD_apply + 三个封装）
- 决议：BH3_test_ud_army（mode 2，敌国陆军 -5%）、BH3_test_ud_navy（mode 3，海军 -5%）
- 指挥官技能：BH3_test_ability_ud（one_time_effect 里调用接口，mode 2，5%）

验证点：
1. 决议版本是否真的扣敌方组织/兵力 → 检验 damage_units 是否接受变量参数、limit = { is_enemy = ROOT } 是否成立；
2. 技能版本是否生效 → 检验 one_time_effect 是否支持 scripted effect 调用、以及它所在作用域是否为国家（不是国家的话需要换写法）。

如果技能版本报错，日志里会看到 one_time_effect 下的 unexpected token 或 unknown effect，把 error.log 对应行发出来即可。


## v5（2026-11-25 晚）：修复 unit_damage 解析错误并加对照实验

日志确认两个解析级错误：
1. is_enemy 不是合法触发器（1.19）→ 改为 has_war_with = ROOT
2. else = { limit = ... } 非法 → 改为 else_if

同时对照组：
- BH3_test_ud_literal_global：damage_units 不带 location（A）
- BH3_test_ud_literal_every：遍历敌国州、state = THIS（B）
- BH3_test_ud_army：接口调用（mode 2，内部就是 B 的写法）
- 技能 BH3_test_ability_ud：one_time_effect 里调接口

请分别点 A/B/接口/技能，记录哪些能让敌方掉组织/兵力。


## 测试结论（v6）

- 不带 location 的 damage_units 完全无效
- 逐州写法（every_enemy_country → every_owned_state → state = THIS）生效
- 接口因此统一改为逐州；mode 3/4 同样逐州（海军按港口/沿海州结算）

> 2026-11-26：新增 BH3_modtest_abilities_long.txt，提供 365 天时长的免疫/半伤/双伤测试技能（immune_long / half_long / double_long）；原技能保持 168 小时不变。

## 袭击拦截实验（2026-11-26）

目标：验证「浮生无敌」能否真正让敌方对己方的袭击变成重大失败。

- 实验A（技能能否置旗标）：技能 BH3_test_ability_flag 的 one_time_effect 尝试设置 BH3_test_ability_flag_fired；若决策「【测试】检测到技能旗标」出现，说明可行。
- 实验B（旗标能否压掉袭击成功率）：覆盖了原版 common/raids/nuclear_raids.txt，给 6 种核打击的 success 公式加了自定义成功率修正：
  - 目标国持有 BH3_test_ability_flag_fired 时，success 概率 -100%
  - 触发条件用 can_target_affect = yes，即由被袭击方（目标国）提供
- 用法：决策「给所有敌国打上无敌标记」→ 对该敌国发动核打击 → 期望结果必为失败/重大失败；再点「清除无敌标记」→ 打击恢复正常随机结果。

### 实验D（钩子可用性）：失败/成功的核打击是否触发 on_nuke_drop

- 测试 mod 新增 common/on_actions/BH3_test_on_actions.txt：on_nuke_drop 设置全局旗标，on_paradrop 同理
- 用法：先「给所有敌国打上无敌标记」→ 对其核打击（应强制失败）→ 若决议「【测试】核爆钩子已触发」出现，说明**失败的空袭仍会触发 on_nuke_drop**，可用于扣一次无敌次数
- 再「清除无敌标记」→ 核打击（成功）→ 同样检查勾子
- 测试完可用「【测试】重置钩子旗标」清干净

> 注意：所有脚本 .txt（abilities/decisions/on_actions/raids/effects/ideas）必须是无 BOM 的 UTF-8；本地化 .yml 才需要 BOM。

### 实验E（成功率修正作用域）：三个变体

为了确认 raid 的 success 公式里 has_country_flag 到底读哪个国家，测试 mod 的 nuclear_raids.txt 现在给每种核打击加了 3 个修正：

- scope A：can_actor_affect = yes + 自身旗标 BH3_test_t_actor（决策「作用域A」给自身打旗标）
- scope B：can_target_affect = yes + 敌国旗标 BH3_test_t_target（决策「作用域B」给敌国打旗标）
- scope C：can_target_affect = yes + FROM = { has_country_flag = BH3_test_t_from }（决策「作用域C」给敌国打旗标）

每个都是 weight = -5.0，只要生效就必然失败。

测试方法：一次只开一个旗标（用「清除作用域旗标」重置），然后对敌国发动核打击 2~3 次：

- A 生效（失败）→ 公式读取发动国
- B 生效 → 公式读取目标国（这是我们需要的，浮生拦截就能用目标国旗标）
- C 生效 → 可以用 FROM 指向目标国
- 三个都不生效 → success 公式可能不接受 has_country_flag 这类触发器，需要换数值变量方案

### 实验F（CIC 经济产能盈余是否可读）

背景：空梦想把造价 buff 的代价改成“持续消耗经济产能盈余（CIC bank）”，但需要先确认脚本能否读取该数值。

- 原版只提供了效果 add_cic（增减 CIC bank），文档里没有读取 CIC 的触发器
- 测试决策：
  - 「【测试】向 CIC 银行加 500」→ 调用 add_cic = 500
  - 「【测试】CIC 可读（check_variable）」→ 只有 check_variable = { cic > 0 } 成立时才可见
  - 「【测试】CIC 可读性写日志」→ 写 BH3TEST cic_gt0 / cic_gt499 到 game.log

测试步骤：点「向 CIC 银行加 500」→ 若「CIC 可读」决策出现，说明 cic 是可读变量；否则说明 CIC 无法被脚本读取，需要改用自维护的“盈余”变量来近似。

## 2026-12-07 无敌机制修复

- BH3_test_ability_immune / BH3_test_ability_immune_long 的 unit_modifiers 改为 str_damage_multiplier = -100、org_damage_multiplier = -100（与黄粱一梦·帝国回响天鹰座同级）
- 新增 common/unit_leader/BH3_modtest_traits.txt：为各测试指挥官技能提供 enable_ability 领袖特质
- on_daily 给非 AI 国家的所有陆军将领补发测试特质；将领界面即可看到并使用这些测试技能
