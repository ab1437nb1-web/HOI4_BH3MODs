# 【真我】刻印：PRC 国家任务设计草案

日期：2026-12-12
状态：设计稿，待确认后实现
命名规范：任务统一为“XX”的挑战”；祝福统一为“XX”的祝福”
目标：PRC 5 个线性国家任务，引入核心圈与自动完成国策机制，全部放在 compat/BH3_TrueSelf 兼容层。

## 一、参考机制

参考 mod：

- D:/SteamLibrary/steamapps/workshop/content/394360/3228475937

该 mod 的核心圈机制：

- 使用 focus_inlay_window 在国策树旁显示核心圈肖像与席位；
- 通过变量 SOV_EX_ascended_advisor_1..7 记录成员；
- 用 SOV_EX_expand_circle_1..3 控制席位扩张；
- 自动完成国策由 EX_SOV_auto_focus 事件链处理：
  - 检查目标 focus 是否处于 shine 状态；
  - complete_national_focus 完成该 focus；
  - 记录自动完成时间，并安排下一轮事件。

PRC 版不照搬 7 席 SOV 结构，而是做 5 席、线性解锁、以历史阶段为任务主线。

## 二、核心圈设计

### 席位与成员

| 席位 | 成员 | 定位 |
|---|---|---|
| 1 | 毛泽东 | 根据地、路线、军事政治总纲 |
| 2 | 周恩来 | 统一战线、外交、情报 |
| 3 | 朱德 | 红军、游击战、正规化 |
| 4 | 刘少奇 | 党建、土地改革、国家建设 |
| 5 | 陈云 | 经济、工业、财政 |

初始只有第 1 席（毛泽东）；每个任务完成增加 1 席。

### 自动完成国策

- 每个核心圈成员对应一条“历史主线 focus 链”。
- 任务开始时，当前成员开始自动完成其 focus 链。
- 每 30 天自动完成链中下一个未完成 focus，前提是前置已满足；不满足则等待。
- 玩家仍可手动选择其他 focus，自动链不占用玩家手动 focus 槽。
- 任务完成条件由该阶段的关键 focus 或战略目标判定。
- 完成后该成员永久进入核心圈，下一任务解锁下一位成员。

实现变量草案：

- PRC_TS_circle_slots：当前席位数 1-5
- PRC_TS_member_1..5：成员是否已加入
- PRC_TS_auto_slot：当前自动链席位
- PRC_TS_auto_index：当前链内第几个 focus
- PRC_TS_auto_timer：距离下一次自动完成的天数
- PRC_TS_task：当前任务 0-5
- PRC_TS_done_1..5

## 三、五个任务

### 1. “星火”的挑战

主题：敦煌立足与红军重建。

开启：

- 国家为 PRC；
- 游戏开始即可开启。

自动链（毛泽东）：

1. PRC_jzdh（进驻敦煌）
2. PRC_dhhy（敦煌会议）
3. PRC_Emergency_Strategy（紧急策略）
4. PRC_zheng_bian_hong_jun（整编红军）
5. PRC_jie_chu_qun_zhong（接触群众）
6. PRC_jljcdzz（建立基层党组织）
7. PRC_zsgmdw（整肃革命队伍）
8. PRC_xxzh_kyly（星星之火，可以燎原）

完成条件：

- 完成 PRC_xxzh_kyly；
- 且 PRC 控制敦煌及周边核心根据地。

奖励：“星火”的祝福

- 周恩来加入核心圈，解锁第 2 席；
- 自动完成链切换到周恩来链；
- 核心圈自动国策间隔保持 30 天。

### 2. “抗日”的挑战

主题：抗日民族统一战线与持久抗战。

开启：

- 已完成“星火”的挑战；
- 自动链：周恩来。

自动链（周恩来）：

1. PRC_quan_mian_kang_zhan（全面抗战）
2. PRC_chi_jiu_kang_zhan（持久抗战）
3. PRC_yjzsll（游击战术理论）
4. PRC_fyyjct（发扬游击传统）
5. PRC_zhan_shu_chuan_cha（战术穿插）
6. PRC_san_san_zhi_zhan_shu（三三制战术）
7. PRC_gcslzfz（贯彻十六字方针）
8. PRC_yun_dong_zhan（运动战）

完成条件：

- 完成 PRC_chi_jiu_kang_zhan 或 PRC_yun_dong_zhan；
- 且已与日本交战。

奖励：“抗日”的祝福

- 朱德加入核心圈，解锁第 3 席；
- 自动国策间隔从 30 天缩短为 25 天；
- 自动完成不再需要目标 focus 处于 shine 状态（直接 complete）。

### 3. “解放”的挑战

主题：解放战争与全国进军。

开启：

- 已完成“抗日”的挑战；
- 自动链：朱德。

自动链（朱德）：

1. PRC_War_of_Liberation（与南京宿敌决战）
2. PRC_guo_gong_nei_zhan（两种命运的对决）
3. PRC_ren_min_zhan_zheng（人民战争）
4. PRC_quan_min_zong_dong_yuan（全民总动员）
5. PRC_zhan_lue_xiang_chi（战略相持）
6. PRC_zhan_lue_jin_gong（战略进攻）
7. PRC_jie_fang_quan_zhong_guo（解放全中国）

完成条件：

- 完成 PRC_jie_fang_quan_zhong_guo；
- 且国民党政权已投降或被消灭。

奖励：“解放”的祝福

- 刘少奇加入核心圈，解锁第 4 席；
- 自动国策间隔缩短为 20 天；
- 自动完成链可以同时处理 2 条（军事 + 政治）队列。

### 4. “建国”的挑战

主题：宣告人民共和国与国家制度建设。

开启：

- 已完成“解放”的挑战；
- 自动链：刘少奇。

自动链（刘少奇）：

1. PRC_cpc_new_china（宣告人民共和国）
2. PRC_ren_min_dai_biao_hui（人民代表会制度）
3. PRC_rmmzzz（人民民主专政）
4. PRC_fzjswyh（西北贸易总局）
5. PRC_pyjsrc（培养建设人才）
6. PRC_yi_wu_jiao_yu（正规义务教育）

完成条件：

- 完成 PRC_rmmzzz；
- 且完成 PRC_cpc_new_china；
- 控制北京/南京等核心城市。

奖励：“建国”的祝福

- 陈云加入核心圈，解锁第 5 席；
- 自动国策间隔缩短为 15 天；
- 核心圈全员获得常驻状态，不再因事件离队。

### 5. “改造”的挑战

主题：社会主义改造与工业化。

开启：

- 已完成“建国”的挑战；
- 自动链：陈云。

自动链（陈云）：

1. PRC_new_democratic_economy（新民主主义经济）
2. PRC_jjzdgc（基建重点工程）
3. PRC_gong_ye_xian_dai_hua（产业整合）
4. PRC_wcgyhgz（完成工业化改造）

完成条件：

- 完成 PRC_wcgyhgz；
- 且工厂数量达到 80 以上。

奖励：“改造”的祝福

- 核心圈 5 人全部常驻；
- 自动国策不再有等待时间（每次 on_daily 完成下一项）；
- 自动链在全部完成后自动停止，避免重复完成。

## 四、核心圈 UI

方案：focus_inlay_window。

- 在 PRC 国策树旁显示 5 个席位；
- 已加入成员显示肖像，未加入显示锁定框；
- 显示当前自动链目标 focus 名称与剩余天数；
- 肖像复用现有：
  - GFX_portrait_prc_mao_zedong
  - GFX_portrait_MAO_Zhou_enlai
  - GFX_portrait_MAO_Zhu_de
  - GFX_portrait_MAO_Liu_Shaoqi
  - GFX_portrait_MAO_Chen_Yun
- 如果 GUI 兼容成本过高，先做“核心圈”决议分类显示成员与自动链状态，再升级为 inlay window。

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

不改主 mod；不改 帝国雄心 的 PRC 国策文件。

## 六、需要确认

1. 5 个任务名是否采用：星火 / 抗日 / 解放 / 建国 / 改造？
2. 核心圈成员是否采用：毛泽东 / 周恩来 / 朱德 / 刘少奇 / 陈云？
3. 自动国策间隔 30 → 25 → 20 → 15 天，最终无等待，是否合适？
4. 是否直接做 inlay window，还是先做决议版核心圈？
5. 任务完成是否按上述 key focus + 战略条件判定？

确认后开始实现 PRC 部分。
