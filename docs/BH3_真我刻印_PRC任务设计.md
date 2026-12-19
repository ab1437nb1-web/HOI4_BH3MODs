# 【真我】刻印：PRC 国家任务设计 v21

最后更新：2026-12-19（第四轮：补全链覆盖、周恩来改接情报/外交/扩张、西部战略决议门控；第五轮：修复 on_daily 计时加速，阶段改为严格串行；第六轮：专属国策点击/倒计时提示、shine 高亮、整风去日期限制；第七轮：普通国策也显示剩余天数与 shine；第八轮：土改路线事件在条件满足时立即触发并补路线门控；第九轮：三个路线事件统一为条件满足次日触发，事件完成后立即推进下一项普通国策；第十轮：经营完成改为四年计划/400 军工厂二选一，并补决战任务可见决议；第十一轮：决战开始补发已完成的经营奖励，速胜改发限时政治点/稳定度加成；第十二轮：远征改接原版台湾/反法西斯路线，重做空军数值，补海空军专属制造商与顾问）
状态：当前生效设计，代码已同步；待实机验证。进度见 [BH3_真我刻印_进度.md](BH3_真我刻印_进度.md)，实现细节见 [BH3_真我刻印_实现记录.md](BH3_真我刻印_实现记录.md)。
命名规范：任务统一为“XX”的挑战；祝福统一为“XX”的祝福

## 一、核心规则

1. 自动完成普通国策统一为 35 天/项，不修改手动国策时间。
2. 核心圈成员并行工作；成员越多，每 35 天完成的国策越多。
3. 核心圈开启仍以原政治线 32 项为门槛；**前三个任务的奖励统一为核心圈槽位，不再是“解锁阶段”**：
   - 完成“星火”“整风”“经营”分别奖励 2 / 4 / 7 个核心圈槽位；槽位由任务完成状态重算；
   - 玩家通过核心圈专属国策自行任命成员；
   - 每名成员有 3 个专属国策，流程严格串行：**第 1 个专属（任命后 70 天）→ 第 1 段普通链全部完成 → 第 2 个专属（再 70 天）→ 第 2 段普通链全部完成 → 第 3 个专属（再 70 天）**。上一段普通链未全部完成时，下一专属国策的 70 天计时不会开始；
   - 第 1 个专属国策开启普通国策链第 1 段，第 2 个开启第 2 段（原阶段 2、3 合并）；第 3 个不再解锁国策链，改为提供成员特色专长；
   - 专属国策未完成时，对应阶段的普通国策自动链不会推进；普通链未全部走完时，下一专属国策不会开始计时；
   - 32 项核心圈开启前置只是独立门槛，不属于任何成员链，也不进入成员筛选器；
   - 完成“东方红，太阳升”后与国共内战开始时各开放一组后期国策，均按分支线归给同一成员，继续沿 35 天普通自动链推进（根节点由原版事件自动完成）。
4. 前三个任务与专属国策阶段进度相互独立：任务只增加槽位，阶段进度按已任命成员自身的顺序推进。
5. **事件类进度不占 35 天普通国策回合**：`PRC_TS.1`（土地路线）/ `PRC_TS.3`（教育路线）/ `PRC_TS.2`（军队路线）由 daily 的 `PRC_TS_try_route_events` 独立检查；条件满足当天只挂 `*_event_pending`，**第二天**（下一次 daily）仍满足才触发。事件选项完成选线后，立即调用对应 `PRC_TS_auto_i` 完成下一项普通国策，并把该成员计时重置为 35 天，再恢复 35 天/项。
6. 世界线修正：
   - CHI 速胜 JAP，PRC 在抗日战争中没有存在感；
   - JAP 外交转向同盟一方；
   - PRC 内战结束后，除台湾外，被同盟方占领的领土会在二战胜利结算时和平交还；
   - 因此不存在“对日本全面反攻”，第五个任务改为内战后海空建设、和平收回台湾、参与反法西斯战争。

## 二、核心圈成员（参考 3800850717）

| 席 | 成员 | 方向 |
|---|---|---|
| 1 | 周恩来 | 情报、外交、对外扩张（原右上政治线改由玩家手动） |
| 2 | 刘伯承 | 军事理论、装甲 |
| 3 | 朱德 | 红军、正规化 |
| 4 | 彭德怀 | 游击、运动战 |
| 5 | 刘少奇 | 党建、土地改革 |
| 6 | 邓小平 | 经济、工业 |
| 7 | 陈云 | 财政、工业 |

毛泽东为核心领袖，不占普通席位。

## 三、任务、核心圈槽位与专属国策

**奖励口径统一：前三个任务的奖励是核心圈槽位，不是解锁阶段。**

| 任务 | 核心圈槽位奖励 | 对专属国策进度的影响 |
|---|---|---|
| “星火”的挑战 | 2 个槽位 | 不直接解锁；成员任命后从第 1 个专属国策开始按 70 天计时，之后与普通链串行 |
| “整风”的挑战 | 4 个槽位 | 不直接解锁，与阶段计时独立 |
| “经营”的挑战 | 7 个槽位 | 不直接解锁，与阶段计时独立 |

- `PRC_TS_slots` 由 `PRC_TS_daily` 按 `PRC_TS_done_1/2/3` 重算为 2/4/7，不再看 `PRC_mzddld` / `PRC_zheng_feng_yun_dong` 的完成状态。
- 原政治线仍负责 32 项核心圈开启门槛与“星火”的完成目标；`PRC_zyzzjkdhy` 不再单独决定 2 槽。
- 所有 7 名成员在槽位解锁后都可以被安排到任意空槽；玩家可以随时撤换。
- 槽位数量与成员阶段进度相互独立：任务不负责解锁阶段，阶段也不反过来增加槽位。

自动链与专属国策规则：

- 每位成员独立计时，每 35 天完成链中下一个可用的普通国策。
- 每名成员有 3 个专属国策，以 70 天为一段由核心圈后台自动完成（不占国策栏）；任命时启动第 1 个的计时，**不再依赖任务解锁**。
- 顺序严格串行：
  1. 任命 → **第 1 个专属国策**（70 天）→ 开启第 1 段普通国策链；
  2. **第 1 段普通链全部完成后**，第 2 个专属国策才开始 70 天计时；完成后开启第 2 段普通链；
  3. **第 2 段普通链全部完成后**，第 3 个专属国策才开始 70 天计时；完成后授予专长，不再开启新链段。
- 门控由 `PRC_TS_stage1_norm_done_1..7` / `PRC_TS_stage2_norm_done_1..7` 判定：上一段普通链的自动目标全部完成后才允许计时递减；第 3 个专属国策完成后不再有后续阶段。
- 第 1 个专属国策完成：核心圈精神升至 I，并开启普通国策链第 1 段。
- 第 2 个专属国策完成：核心圈精神升至 II，并开启普通国策链第 2 段（原阶段 2 与阶段 3 合并）。
- 第 3 个专属国策完成：核心圈精神升至 III，并授予该成员的专长精神；不再解锁新的国策链。
- 不修改普通国策原始完成时间。

## 四、独立核心圈国策簇（参考 3800850717 排版）

- 整块核心圈专区放在主树最右侧（主树最右为 x=44），不与主政治线混排。
- 根国策 `PRC_TS_circle_root` 位于 (58,8)；32 项最少前置完成后由 daily 自动完成，7 个成员任命国策以根国策为前置；任命还要求有空余槽位（`PRC_TS_slots > PRC_TS_assigned_count`）。
- 根国策下方 7 列、列间距 2 格：x=52/54/56/58/60/62/64，依次对应周恩来、刘伯承、朱德、彭德怀、刘少奇、邓小平、陈云；y=10 为任命，y=11/12/13 为第 1/2/3 个专属国策。
- 每名成员 1 个任命国策 + 3 个专属国策。专属国策 `cost=10`（70 天），`available` 用 `custom_override_tooltip` 显示“倒计时 / 等待 / 已完成”并始终 `always = no`，玩家不能手动点击，只由核心圈后台计时自动完成。
- 3 个专属国策按成员特色命名；第 3 个的 `completion_reward` 除升级精神外，还授予 `BH3_TS_PRC_legacy_<成员>` 专长精神，并把普通国策链计时器重置为 35 天。第 1 个的 70 天计时由任命触发；第 2、3 个的 70 天计时分别要等前一段普通链全部完成后才开始。
- **点击/悬停提示（仿超级苏联）**：点击/悬停专属国策时，`available` 的 `custom_override_tooltip` 按状态显示：未任命、未轮到、等待上一段普通链、倒计时（`[?PRC_TS_stage_timer_<N>]`，格式“剩余 X/70 天”）、已完成；倒计时还显示完成后的精神/链段/专长效果。
- **高亮效果**：仅当前处于 70 天倒计时的专属国策用 `activate_shine_on_focus` 点亮，其余状态与完成、未任命、等待时用 `deactivate_shine_on_focus` 熄灭（由 daily 末尾的 `PRC_TS_update_shine` 维护）。
- **普通国策的当前进度提示**：daily 末尾的 `PRC_TS_find_normal_target_1..7` 复制自动链条件做“只读预选”，把该成员下一项会完成的普通国策 id 写入 `PRC_TS_normal_target_i`（不执行事件/flag 等副作用）；该成员普通国策的 `available` 首分支显示 `剩余 X/35 天`，`PRC_TS_update_normal_shine` 只给当前普通国策点亮 shine。真正完成仍是 `PRC_TS_auto_i` 在 35 天到期时执行。
- 阶段图标使用参考 mod 同款：`GFX_PRC_ICF_zhou_1`…`GFX_PRC_ICF_chen_3`（纹理均来自 帝国雄心 3672464695）。

| 成员 | 第 1 个专属国策 | 第 2 个专属国策 | 第 3 个专属国策（专长） |
|---|---|---|---|
| 周恩来 | 求同存异 | 统一战线 | 折冲樽俎 |
| 刘伯承 | 校场演兵 | 合同战术 | 铁甲雄师 |
| 朱德 | 建军铸魂 | 正规整军 | 三军统帅 |
| 彭德怀 | 游击烽火 | 百团破袭 | 横刀立马 |
| 刘少奇 | 党的建设 | 土改新篇 | 修养铸魂 |
| 邓小平 | 发展生产 | 工业布局 | 百业兴邦 |
| 陈云 | 统一财经 | 统筹供给 | 红色管家 |

## 五、核心圈开启前置、基础链与两组后期国策

按原政治线从开局到 `PRC_zyzzjkdhy` 的最短路线，开启核心圈共需要 **32 个国策**。这些是**开启门槛，不是成员链内容**：

- 不归属于任何成员，不进入 7 条 `search_filters`，也不挂 `PRC_TS_auto_*` 的自动完成锁定；
- 玩家按原国策树正常完成（其中 4 个由原 mod 事件自动完成，见 5.1）；
- `PRC_TS_core_circle_prereqs` 检查除 `PRC_zyzzjkdhy` 外的 31 项，`PRC_TS_core_circle_minimum` 再加 `PRC_zyzzjkdhy`；“星火”在 31 项完成时开启，32 项全完成后根国策 `PRC_TS_circle_root` 自动完成。槽位另由前三个任务决定（§3），不再随根国策完成自动增加。

### 5.1 核心圈开启前置（32 项，仅开启门槛）

以下仅按原树相邻关系分组，便于阅读，**不是成员分工**：

- 政治线（8）：`PRC_jzdh` → `PRC_dhhy` → `PRC_llgcgj` → `PRC_xie_tong_bing_jin` → `PRC_xhrzrj` → `PRC_xxzh_kyly` → `PRC_cpc_six_conference` → `PRC_zyzzjkdhy`
- 西北线（5）：`PRC_chong_zhen_hong_jun` → `PRC_kdsqgjd` → `PRC_zhu_dong_chu_ji` → `PRC_jie_fang_xi_bei` → `PRC_xi_bei_de_sheng_li`
- 红军与指挥（4）：`PRC_Emergency_Strategy` → `PRC_zheng_bian_hong_jun` → `PRC_zsgmdw` → `PRC_cjzhjg`
- 全面抗战与游击（4）：`PRC_qing_jiao_tu_fei` → `PRC_quan_mian_kang_zhan` → `PRC_shi_shi_nan_liao` → `PRC_clxbgfzf`
- 党群与根据地（5）：`PRC_jie_chu_qun_zhong` → `PRC_jljcdzz` → `PRC_ggjczq` → `PRC_lv_zhou_ken_huang` → `PRC_hui_gui_wen_din`
- 经济与生产（3）：`PRC_she_li_zhuan_yun_zhan` → `PRC_qqwzyz` → `PRC_cqyzxd`
- 军工与干部（3）：`PRC_qqjsgw` → `PRC_gan_bu_pei_xun` → `PRC_wu_qi_huan_zhuang`

其中 `PRC_jzdh`、`PRC_cpc_six_conference`、`PRC_quan_mian_kang_zhan`、`PRC_shi_shi_nan_liao` 在原树中 `available = { always = no }`，由原 mod 的 `PRC_zhuxian.13` / `.23` / `.102` 等事件完成；其余为原树正常可点的国策。兼容层不修改这些事件。

> 2026-12-19 修正：此前曾把 32 项分给成员并放入自动链；现已从 `PRC_TS_auto_1..7`、`search_filters` 与自动锁定条件中全部移除。核心圈根国策仍须 32 项齐备后自动完成。

### 5.2 各成员两段式基础自动链（2026-12-19 第四轮补全）

> 第四轮把 32 项前置以外、原先未进入筛选器的 79 个国策按主题补齐，其中 **73 个进入筛选器**；79 项内余下 4 个玩家/事件根和 2 个不可达旧互斥子节点仍不筛选、不自动，另将原先已筛选但不可达的 `PRC_chi_jiu_kang_zhan` 一并移除（合计 3 个不可达节点，§5.7 末）。补全后：**自动目标 160 个（162 次调用，去重 160）**；7 个成员筛选器**并集 200 项 = 自动链 160 + 核心圈专属 28 + 非自动 12（5 个西部战略门控 + 4 个原版事件节点 + 3 条军队路线）**。
>
> 第 1 个专属国策开启第 1 段，第 2 个开启第 2 段；第 3 个只给专长精神。`PRC_TS_circle_root` 仍由 32 项开启前置门槛完成，32 项本身仍不进入任何成员链或筛选器。
>
> **第四轮释放**：原周恩来的 13 个右上政治线国策（`PRC_mzddld` → `PRC_cpc_shi_wu` → `PRC_gmtyzx` → `PRC_zxqgdz` → `PRC_tzxcgz` → `PRC_dang_ling_dao_yi_qie` → `PRC_mzjzzyz`；`PRC_sjlymdl` → `PRC_lcjgmdz` → `PRC_gzwmdxx` → `PRC_zdddzf` → `PRC_zheng_feng_yun_dong` → `PRC_dlswtdrgjy`）全部解除筛选、自动目标与自动锁定，交回玩家手动；`PRC_TS_active_task = 2` 的旧日期门控随同删除。任务 2 仍由 `PRC_TS_daily` 在玩家完成 `PRC_zheng_feng_yun_dong` 后结算（须先点任务决议启动）。
>
> 以下 `→` 为自动链顺序；条件未满足时该步等待或跳过。§5.3 东方红组与 §5.4 战时组另列。

- **ZHOU**
  - 第 1 段（5）：`PRC_gjzzbwj` → `PRC_zhong_yang_she_hui_bu` → `PRC_zhong_yang_qing_bao_bu` → `PRC_zytbgzwyh` → `PRC_xbrmzfaqzb`
  - 第 2 段：先按条件处理 §5.3 东方红组（若 `PRC_dfh_tys` 已完成）；否则/之后进入扩张与外交：`PRC_da_mo_feng_sha` → 由 §5.7 的五个决议分别完成 `PRC_xbgmzlfz`、`PRC_jie_fang_xin_jiang`、`PRC_jie_fang_xi_zang`、`PRC_llwlbt`、`PRC_xi_kang_shi_wu` → 满足时自动 `PRC_cqsyxmly`（需解放西藏）、`PRC_xzyscgm`（需解放新疆）、`PRC_zmgmtm`（需中蒙谈判 flags）、`PRC_yqmskdb`、`PRC_rmzflb`（需原版大会完成 `PRC_fmgrmdbdh`）、`PRC_hui_gui_zhong_yang`（需 `PRC_fjgtqwj` 与内蒙古归来）；另有 `PRC_fang_yan_shi_jie`（需 `PRC_cpc_new_china`）→ `PRC_ytzbjzz` → `PRC_sjrmdffxsdz`（需对德/意战争或帝国雄心超事件）。
- **LIU_BOCHENG**
  - 第 1 段：`PRC_zjbdll` → `PRC_yqsljg`
  - 第 2 段：`PRC_yrsstkjs` → `PRC_ybxdzz` → `PRC_zjzjbd` → `PRC_ji_xie_hua_gai_zhuang` → `PRC_zztkscyf` → 完成装甲前置后等待三路线全部前置齐备（`PRC_TS.2` 由朱德链在八项前置齐全后触发）→ 事件只完成所选的一条路线；其余两条互斥路线保持不完成（三条路线均保留 `search_filters` 与 `PRC_TS_auto_2` 自动锁定，不属于自动目标）→ 选线并自动完成 `PRC_xdhrmgmjd` 后进入 §5.4 战时组
- **ZHU_DE**
  - 第 1 段：`PRC_zgzygmjswyh` → `PRC_fybtgmdzll` → `PRC_xxxdhzyjdll`
  - 第 2 段：`PRC_gfzfrmgmjswyh` → `PRC_ye_zhan_jun` → `PRC_ybxdzz` → `PRC_xdhbbbd` → `PRC_xdhpbbd` → 补齐三路线其余前置 `PRC_cpc_army_pbxx` → `PRC_huo_pao_xian_dai_hua` → `PRC_wssszzs` → `PRC_hchbbjs`；与刘伯承链的装甲前置一起，八项前置全部齐备后由朱德链弹 `PRC_TS.2` 三选一 → 选线后立即完成 `PRC_xdhrmgmjd`（原版 OR 前置）→ §5.4 战时组（优先）→ 无战时条件时补全其余 12 项：`PRC_fzssbq` → `PRC_kdsszbyz` → `PRC_tszzscyf` → `PRC_sdjlbxzy` → `PRC_kdhjxcd` → `PRC_jszzwy` → `PRC_dyxfmfzy` → `PRC_zgrmjszzdx` → `PRC_jun_shi_gong_ye_jv` → `PRC_xi_bei_bing_gong_chang` → `PRC_zggnhjjsxy` → `PRC_ren_min_wu_zhuang_bu`
- **PENG_DEHUAI**
  - 第 1 段：`PRC_yjzsll` → `PRC_fyyjct`
  - 第 2 段：`PRC_zhan_shu_chuan_cha` → `PRC_san_san_zhi_zhan_shu` → `PRC_gcslzfz` → `PRC_yun_dong_zhan` → `PRC_you_di_shen_ru` → `PRC_fang_yu_tai_shi` → `PRC_dyrmqz` → `PRC_rmzzdwydh` → §5.4 战时组（优先）→ 无战时条件时补全 `PRC_jjfwjjy` → `PRC_ghzsll` → `PRC_lyjcwl`
- **LIU_SHAOQI**
  - 第 1 段：`PRC_ge_ming_xin_pian_zhang` → `PRC_rmdshzy` → `PRC_gfzftdggf`
  - 第 2 段：触发 `PRC_TS.1` → 二选一土地路线：彻底土地革命 `PRC_msdztd` → `PRC_pjfptd`；温和土地政策 `PRC_whtdzc` → `PRC_jian_zu_jian_xi` → `PRC_kzsmyd` → `PRC_jflkdz` → 触发 `PRC_TS.3` → 二选一教育路线：群众教育 `PRC_zxqzjy` → `PRC_jcqzbf` → `PRC_chuang_ban_ye_xiao` → `PRC_lao_dong_yu_zhi_shi`；正规义务教育 `PRC_yi_wu_jiao_yu` → `PRC_pjcdjy` → `PRC_sfjyzd` → `PRC_tgjcqzsz` → `PRC_shzywhjy`
  - 完成教育路线后补 DFH 前置：`PRC_fa_dong_qun_zhong` → `PRC_chdfxb` → `PRC_fu_chi_zi_geng_nong` → `PRC_chuang_ban_ren_min_bao` → `PRC_shzyhqx` → `PRC_xsdzgrm` → `PRC_gfzfxbrmzf` → `PRC_xmjjbx`（需 `PRC_new_democratic_economy`）→ `PRC_sxjcmz` → `PRC_lao_dong_zui_guang_rong` → `PRC_scfjlx` → `PRC_xbgnlmzgh`（需 `PRC_da_sheng_chan_yun_dong`）→ `PRC_ren_min_dai_biao_hui` → `PRC_rmmzzz` → `PRC_wlgmhdwl` → `PRC_ywzledz` → `PRC_gngmdxfd` → `PRC_yxdzgrm` → 之后进 §5.3 东方红组
- **DENG_XIAOPING**
  - 第 1 段：`PRC_new_democratic_economy` → `PRC_sczljtsy` → `PRC_slyzgyjs` → `PRC_jjzdgc`
  - 第 2 段：`PRC_pqslgcs` → `PRC_pxjsgr` → `PRC_gszgyj` → `PRC_shi_you_kai_cai_jv` → `PRC_xbjxzzc` → `PRC_xi_bei_tie_lu_jv` → `PRC_gong_ye_xian_dai_hua` →（等待 `PRC_four_year_plan_completed`）→ `PRC_wcgyhgz` →（需 `PRC_communist_ideal`）`PRC_ggxmzzyjj` → `PRC_beizhanbeihuang`；其后（不需 DFH）补全 `PRC_gong_si_he_ying` → `PRC_da_sheng_chan_yun_dong` → `PRC_jlnyhzs` → `PRC_jlgsyhzs` → `PRC_gzswayh` → `PRC_jsjjyx` → `PRC_kuo_jian_fa_dian_chang` → `PRC_yjzzjs` → `PRC_jszzgy`
- **CHEN_YUN**
  - 第 1 段：`PRC_fzjswyh` → `PRC_pyjsrc` → `PRC_gong_ye_xian_dai_hua`
  - 第 2 段：`PRC_gfjswyh` → `PRC_jbzzwyh` → `PRC_rmgfjswyh` → `PRC_zykcwyh` → `PRC_zyjgzj` → `PRC_xbbqgyjt` → `PRC_xbdytkzzc`（需 `PRC_zykcwyh`）

补充规则：

- 共享节点：`PRC_ybxdzz` 同时属于刘伯承、朱德链；`PRC_gong_ye_xian_dai_hua` 同时属于邓小平、陈云链（两条链合计 162 次调用、160 个去重目标）。
- 原周恩来的第 2 段日期门控已全部移除：`PRC_sjlymdl`（1937.8.1）、`PRC_lcjgmdz`（1938.6.1）、`PRC_gzwmdxx`（1939.9.1）、`PRC_zdddzf`（1940.1.1）的 `date >` 条件已从原版副本删掉；这些国策仍回归玩家手动线、不在自动链内。
- 彭德怀线仍不自动 `PRC_chi_jiu_kang_zhan` 及其子节点 `PRC_ygmdjq`、`PRC_chtyzx`：原树中它 `available = always no`，与必需的 32 前置 `PRC_shi_shi_nan_liao` 互斥；`PRC_chtyzx` 的奖励还会把 CHI 拉入 PRC 阵营。该枝从筛选器/锁定中移除，保持原版不可达状态，免被错误覆盖。
- 军队三路线的共同前置在事件前全部完成：`PRC_ji_xie_hua_gai_zhuang`、`PRC_zztkscyf`（装甲），`PRC_xdhbbbd` → `PRC_wssszzs`、`PRC_hchbbjs`（步兵），`PRC_xdhpbbd` → `PRC_cpc_army_pbxx`、`PRC_huo_pao_xian_dai_hua`（炮兵）共 8 项齐备后，才由朱德链触发 `PRC_TS.2` 三选一。事件只完成所选的一条路线，另两条互斥路线不补齐；三条路线仍保留 `search_filters` 与 `PRC_TS_auto_2` 自动锁定（选线只通过事件）。选择后链先完成 `PRC_xdhrmgmjd`（原版单块 OR prerequisite），不需要也不应该补齐三条路线。
- 刘少奇补齐 DFH 前置时会把同为互斥的 `PRC_shzyhqx`/`PRC_xsdzgrm`、`PRC_gngmdxfd`/`PRC_yxdzgrm` 依次完成（与既有的 `PRC_wlsyrez`/`PRC_wlsybypdrez` 同理）；原版 `PRC_dfh_tys` 由此才可能被玩家点到。
- 工业国策链调整保留：`PRC_pqslgcs`、`PRC_pxjsgr` 在邓小平第 2 段；`PRC_wcgyhgz` 等待 `PRC_four_year_plan_completed`；`PRC_ggxmzzyjj` 等待 `PRC_wcgyhgz` 与 `PRC_communist_ideal`。

### 5.3 “东方红，太阳升”后续组（14 项）

完成 `PRC_dfh_tys` 后，原版 `PRC_zhuxian.38` 完成根国策 `PRC_communist_ideal`，其下 13 项按原树分支整线归属（**其原树前置链已在本轮由刘少奇/邓小平链补全，东方红才可到达**）：

- **周恩来（8）**：`PRC_communist_ideal`（根；事件兜底）→ `PRC_rmgmzzc` → `PRC_wlsyrez` / `PRC_wlsybypdrez` → `PRC_jgmjxdd` → `PRC_xzzdsl` / `PRC_xqgdjf` → `PRC_mao_ze_dong_si_xiang`
- **刘少奇（4）**：`PRC_jie_ji_dou_zheng` → `PRC_jun_min_tuan_jie` → `PRC_wlgczyfdzs` → `PRC_li_shu_hua_kai`
- **邓小平（2）**：`PRC_ggxmzzyjj` → `PRC_beizhanbeihuang`

说明：

- 该组根 `PRC_communist_ideal` 正常由原版事件完成；周恩来链进入第 2 段后，若 `PRC_dfh_tys` 已完成而根未完成，会兜底补完成它（防止事件/读档卡死；原 `PRC_dlswtdrgjy` 前置已随政治线释放而移除）。
- 周恩来线把原版互斥的 `PRC_wlsyrez` 与 `PRC_wlsybypdrez` 都作为同一线后续依次完成（参考 380 的自动聚焦顺序；`complete_national_focus` 不受互斥限制）。
- `PRC_wlgczyfdzs` 需同时具备 `PRC_jie_ji_dou_zheng`（刘少奇）与 `PRC_ggxmzzyjj`（邓小平）；`PRC_li_shu_hua_kai` 需 `PRC_wlgczyfdzs`、`PRC_mao_ze_dong_si_xiang`（周恩来）和 `PRC_wlsyrez` / `PRC_wlsybypdrez` 之一。自动链在这些条件满足前等待。
- `PRC_ggxmzzyjj` 从邓小平基础第 2 段的末尾移到该组、由 `PRC_communist_ideal` 门控，之后顺序完成 `PRC_beizhanbeihuang`。

### 5.4 战时组（22 项）

内战开始（`PRC_zhuxian.72`）后，根国策 `PRC_guo_gong_nei_zhan` 自动完成并开放战时组。其下的分支整条线归属：

- **彭德怀（6）**：`PRC_ren_min_zhan_zheng` → `PRC_quan_min_zong_dong_yuan` / `PRC_zhan_shi_pei_ji` → `PRC_kdbyzz` / `PRC_kddfrmwz` / `PRC_dhgjdzz`
- **刘伯承（7）**：`PRC_cun_ren_shi_di` → `PRC_kong_jian_huan_shi_jian` / `PRC_wljfsy` / `PRC_wgmlxhz` → `PRC_zhan_lue_xiang_chi` → `PRC_ren_min_zhi_qian` / `PRC_ren_min_zi_di_bing`
- **朱德（8）**：`PRC_zhan_lue_jin_gong` → `PRC_chi_jiu_gong_shi` / `PRC_yi_qie_wei_sheng_li` → `PRC_fqjsgs` / `PRC_tjcspd` / `PRC_xiang_hua_bei_jin_jun` → `PRC_da_guo_chang_jiang_qv` → `PRC_jie_fang_quan_zhong_guo`

说明：

- 根 `PRC_guo_gong_nei_zhan` 由原版事件自动完成，不占成员自动链；其外的 21 项分别接在彭德怀、刘伯承、朱德的基础第 2 段之后。
- 所有战时自动链节点都要求 `PRC_TS_war_group_active`（与 CHI 交战且未取得全国胜利）；战争结束后暂停。
- `PRC_ren_min_zi_di_bing` 等待原版事件设置的 `PRC_jfzz_2`；`PRC_fqjsgs`、`PRC_tjcspd`、`PRC_xiang_hua_bei_jin_jun`、`PRC_da_guo_chang_jiang_qv` 等等待 `PRC_jfzz_3`（由事件 `.95` / `.96` 逐次设置），不提前完成。
- `PRC_jie_fang_quan_zhong_guo` 在 `PRC_kddfrmwz`、`PRC_dhgjdzz`、`PRC_ren_min_zi_di_bing`、`PRC_ren_min_zhi_qian`、`PRC_da_guo_chang_jiang_qv` 全部完成后才由朱德完成。
- **陈云本轮不接新组**，原有财政/军工线不变；战后 `PRC_cpc_new_china` 等不属于本组，未纳入自动链。
- 第四轮新增的朱德/彭德怀军事补全（§5.2）在战时条件不满足时执行，战时组优先；不会卡住战时节点。
### 5.5 土地改革首次取消（原版机制，禁止绕过）

- 原版 `PRC_gfzftdggf`（西北人民政府土地改革法）完成后 5 天，`PRC_zhuxian.41` 设置 `PRC_minzumaodun`；`PRC_msdztd`、`PRC_whtdzc`、`PRC_pjfptd` 等土改路线国策的 `available` 随即变为 false，**第一次点上的土改路线会被取消**。
- 之后需要进入 `PRC_policy_towards_nationalities` 决议分类，依次完成 5 个各 7 天的决议（`PRC_Engage_deeply_people_lives` → `PRC_Establish_grassroots_units` → `PRC_Attracting_disadvantaged_ethnic_groups` → `PRC_divorce_religion_from_government` → `PRC_Respect_freedom_belief`），最后一个决议清除 `PRC_minzumaodun`。
- 兼容层 `PRC_TS.1` 路线选择事件只在 `PRC_Engage_deeply_people_lives_complete` 已设置且 `PRC_minzumaodun` 已清除后才触发；在此之前刘少奇第 2 段的土改线自动暂停，不绕过原版事件。
- **事件类进度统一（第九轮）**：三个路线事件都不再由 `PRC_TS_auto_*` 的 35 天计时触发。daily 末尾 `PRC_TS_try_route_events` 检查三个 `PRC_TS_event_*_ready` 条件：满足当天设 `PRC_TS_*_event_pending`；次日仍满足才清 pending、设 `PRC_TS_*_event_fired` 并触发对应事件（条件失效则清 pending）。`PRC_TS_auto_*` 中原来的自动事件分支已改为等待分支，防止提前触发或掉进后续路线。
- **事件完成即推进**：`PRC_TS.1`/`.3`/`.2` 每个选项在设置路线并完成该路线首个国策后，立即调用对应 `PRC_TS_auto_5`/`PRC_TS_auto_3` 完成下一项普通国策，并把 `PRC_TS_timer_5`/`PRC_TS_timer_3` 重置为 35 天；随后刷新 `PRC_TS_normal_target_i` 与普通 shine。
- **防绕过**：`PRC_kzsmyd` 与 `PRC_jflkdz` 两个公共后续节点在 `PRC_TS_auto_5` 和 `PRC_TS_find_normal_target_5` 中都加了“已选土地路线（revolution 或 moderate）flag”门控；事件已弹但玩家尚未选线时不会提前完成这两个国策，选线后正常继续。

### 5.6 政治顾问效果统一

原版有 10 个自动链国策在 `completion_reward` 里按政治顾问 flag 分成强弱两档。现已统一采用**较强一档**（把奖励内的 flag 条件改为 `always = yes`，不要求对应顾问在任）：

- `PRC_wangguanlan_flag`：`PRC_msdztd`、`PRC_pjfptd`、`PRC_whtdzc`、`PRC_jian_zu_jian_xi` → 采用更多工业槽/工厂的分支（并保留原版的 `PRC_tie_wan_tu_gai` 等）；
- `PRC_gaogang_flag`：`PRC_gszgyj`、`PRC_xbjxzzc` → 采用更多工厂/更高科技加成、较短 `PRC_gongyejianshe` 时限（60 天）的分支；
- `PRC_pengzhen_flag` → `PRC_lao_dong_yu_zhi_shi`、`PRC_wangjiaxiang_flag` → `PRC_shzywhjy`、`PRC_lifuchun_flag` → `PRC_xi_bei_tie_lu_jv`、`PRC_zhangwentian_flag` → `PRC_pyjsrc`：统一无条件获得对应精神。

未改动 `PRC_dlswtdrgjy` 的 `has_country_leader = 毛泽东` 条件（领袖能力，不是政治顾问）。

### 5.7 西部战略决议门控（第四轮新增）

- 原 `PRC_xbgmzlfz`（西北革命战略方针）、`PRC_jie_fang_xin_jiang`（解放新疆）、`PRC_jie_fang_xi_zang`（解放西藏）、`PRC_llwlbt`（联络乌兰巴托）、`PRC_xi_kang_shi_wu`（西康事务）改为**决议门控**：不再由自动链直接完成，避免玩家实际扩张节奏与自动链不一致时被强制开战。
- 新分类 `PRC_TS_westward_group`（`common/decisions/PRC_TS_westward_decisions.txt`）在 `PRC_TS_auto_1`（周恩来已任命 flag）存在且 `PRC_da_mo_feng_sha` 完成时显示；五决议为：
  1. `PRC_TS_west_policy` → `complete_national_focus = PRC_xbgmzlfz`
  2. `PRC_TS_west_xinjiang` → `PRC_jie_fang_xin_jiang`（需先完成西北革命战略方针）
  3. `PRC_TS_west_xizang` → `PRC_jie_fang_xi_zang`（同上）
  4. `PRC_TS_west_mongolia` → `PRC_llwlbt`（同上）
  5. `PRC_TS_west_xikang` → `PRC_xi_kang_shi_wu`（需先完成解放西藏）
- 五个门控国策保留 `FOCUS_FILTER_PRC_ZHOU`，并挂 `PRC_TS_auto_1` 手动锁定；决议只调用 `complete_national_focus`，触发原国策的 completion_reward 与事件。`PRC_TS_auto_1` 只在相应门控的 `has_completed_focus` 为真后才推进后续（`PRC_cqsyxmly`、`PRC_xzyscgm`、`PRC_zmgmtm` 等）。
- **不会因未点决议而死锁**：未点的门控只会让其相关分支等待，其他已满足条件的自动国策/玩家手动政治线照常；分类与决议保留到五项全部完成，可任意时刻回头点。
- `PRC_ce_hua_qi_yi` 不设自动目标（原版西康起义决议链 `PRC_zhuxian.58` 完成）；`PRC_fmgrmdbdh`、`PRC_zynmgdtz`、`PRC_fjgtqwj` 同样由原版决议/事件完成，仍留在筛选器中。这 4 个节点 + 5 个门控国策 = 9 个“筛选器覆盖但不自动”的国策；另有 3 条军队路线保留筛选与自动锁定，由 `PRC_TS.2` 事件选线完成，不列入自动目标（非自动覆盖合计 12 项）。

## 六、五个任务

前三个任务统一只奖励**核心圈槽位**（2 / 4 / 7），不负责解锁专属国策或阶段。阶段进度由成员任命后的专属国策顺序推进（§3、§4）。

| # | 任务 | 开启条件 | 完成条件 | 奖励 |
|---|---|---|---|---|
| 1 | “星火”的挑战 | 完成 32 项最少前置中的前 31 项（§5） | PRC_zyzzjkdhy（中央政治局扩大会议）完成 | 解锁 2 个核心圈槽位 |
| 2 | “整风”的挑战 | 完成“星火” | PRC_zheng_feng_yun_dong（整风运动）完成 | 解锁 4 个核心圈槽位 |
| 3 | “经营”的挑战 | 完成“整风”，且至少 250 座民用工厂 | 原版 `PRC_four_year_plan_completed` 已设置，**或**军用工厂数量 > 400 | 解锁全部 7 个核心圈槽位 |
| 4 | “决战”的挑战 | 完成“整风”；1941.6 后与 CHI 交战 | 在内战初期坚守至少 3 个要点州 90 天 | 解锁内战策反敌军决议 |
| 5 | “远征”的挑战 | 内战结束/PRC 建国 | 完成海空建设并和平收回台湾、参与反法西斯战争 | 开局即解锁海空建设与远征机制，完成时给最终祝福 |

> 实现说明：槽位由 `PRC_TS_daily` 按任务完成变量 `PRC_TS_done_1/2/3` 重算为 2/4/7；任务 1–3 不再设置阶段解锁标记，原 `PRC_TS_stage_unlocked_*` 已移除。三个任务的完成都必须先由玩家在任务决议中点击启动；任务进度不会自动因完成某国策而启动。

### 1. “星火”的挑战

开启：

- 完成 §5.1 的 32 项核心圈开启前置中的前 31 项（即除 `PRC_zyzzjkdhy` 外的全部国策）。

完成：

- 完成 PRC_zyzzjkdhy（中央政治局扩大会议）。
- 这 32 项仅用于开启门槛，不是成员链目标；完成前 31 项时“星火”可开启，32 项全完成后根国策 `PRC_TS_circle_root` 自动完成。

奖励：“星火”的祝福

- 解锁 2 个核心圈槽位；
- 不直接解锁任何专属国策或阶段；成员任命后按专属国策顺序自动推进；
- 普通国策自动链维持 35 天/项。

### 2. “整风”的挑战

开启：

- 完成“星火”。

完成：

- 由玩家沿原政治线手动完成 `PRC_zheng_feng_yun_dong`（整风运动），完成后进入 `PRC_TS_daily` 的完成结算。

奖励：“整风”的祝福

- 解锁 4 个核心圈槽位；
- 不直接解锁专属国策或阶段；
- 普通国策自动链维持 35 天/项。

说明：

- 原设计中的“1940 年后开启、必须在 1941.6.1 前完成、逾期失败并冷却 90 天重试”随任务改名一并取消；整风运动路径上的 4 个原版 `date >` 门槛也已移除（见 §5.2），其余国策前置仍按原树。
- 姓名与条件互换后，`整风` 是第 2 个任务，`经营` 是第 3 个任务。
- 2026-12-19 第四轮：`PRC_mzddld` 至 `PRC_dlswtdrgjy` 的 13 个右上政治线国策已从周恩来自动链/筛选器/锁定中释放，整风运动改由玩家亲手完成；任务 2 的“开始任务 → 完成 `PRC_zheng_feng_yun_dong` 后结算”流程不变。

### 3. “经营”的挑战

开启：

- 完成“整风”；
- 至少有 250 座民用工厂（`num_of_civilian_factories > 249`）。

完成：

- 完成原有的四年重工业计划（原版决议第 4 阶段完成时设置的 `PRC_four_year_plan_completed`）**或**军用工厂数量大于 400（`num_of_military_factories > 400`）——两者满足其一即可。

奖励：“经营”的祝福

- 解锁全部 7 个核心圈槽位；
- 不直接解锁专属国策或阶段；
- 普通国策自动链维持 35 天/项。

说明：

- 原第 3 个任务的“1940 年之后”日期解锁条件改为 250 座民用工厂；原任务 3 的失败/重试机制一并移除。
- **“经营”不是“决战”的前置**：任务 4 仍按原“完成整风”语义，以任务 2“整风”完成为开启条件，避免原版四年计划在开战时被 `PRC_four_year_plan_locked_flag` 锁定、导致任务 3 战后才能完成却永久错过战争窗口。“经营”可在开战后留待战后完成，不阻塞“决战”与“远征”。
- 若任务 3“经营”仍处于进行中，任务 4（内战开战）/任务 5 的自动开始条件允许抢占 `PRC_TS_active_task = 3`；任务 3 保持未完成状态，可先后续完成“决战/远征”，再重新启动“经营”。
- **决战可见化（第十轮）**：新增任务决议 `PRC_TS_task_4`；整风后可见，满足 `date > 1941.6.1` 且与 CHI 交战时可用（任务空闲或 `PRC_TS_active_task = 3`），点击即 `PRC_TS_start_4`。`PRC_TS_daily` 的自动启动保留，因此在开战后的 daily 或玩家点击时都会进入任务 4；手动入口是兜底，不是前置。
- **经营奖励补发（第十一轮）**：`PRC_TS_start_4` 开头与 daily 的 `active_task = 4` 分支都会检查：若 `PRC_TS_done_3 = 0` 且 `PRC_TS_jingying_complete_ready`（四年计划完成或军工厂 > 400），立即调用 `PRC_TS_grant_task3_reward`（done3=1、`BH3_TS_PRC_jingying_blessing`、`PRC_TS_slots=7`）。因此手动点击任务 4、自动抢占经营、以及已处于 active_task=4 的旧存档，都会补齐经营奖励；`done_3` 仍为 1 后不再算“未完成经营”。
- 工业国策链同步调整：`PRC_pqslgcs`、`PRC_pxjsgr` 已加入邓小平第 2 段自动链，补齐原版四年计划第 2 阶段的前置；`PRC_wcgyhgz` 自动完成前等待 `PRC_four_year_plan_completed`，避免提前完成触发原版 `cancel_trigger`；`PRC_ggxmzzyjj` 再等待 `PRC_wcgyhgz` 完成。详见 §5.2 补充规则。

### 4. “决战”的挑战

开启：

- 完成“整风”（任务 2；“经营”不是前置）；
- 1941.6 后，CHI 对 PRC 宣战（AI_CHI_war_PRC）。
- 自动：`PRC_TS_daily` 在 `PRC_TS_done_2=1`、`PRC_TS_done_4=0`、`date > 1941.6.1`、`has_war_with = CHI`、`PRC_TS_active_task` 为 0 或 3 时调用 `PRC_TS_start_4`。
- 可见化：`PRC_TS_task_4` 决议在整风后出现；满足开战日期且任务空闲/经营进行中时可手动点击 `PRC_TS_start_4`。自动开始后该决议不可再点。

完成：

- **坚守要点型**：在内战开始后的防御阶段，至少同时控制以下 5 个要点州中的 3 个：
  - 622（敦煌，PRC 首都）
  - 1041（成都）
  - 746（鄂尔多斯）
  - 1046（榆林）
  - 283（甘肃）
- 连续保持 90 天；
- 期间如果同时控制数少于 3，计时清零并重新累计；
- 不要求打到南京、不要求 CHI 投降，奖励在战争前期发放。
- **速胜型（第十一轮）**：若在内战开始后 90 天内击溃 CHI（`CHI has_capitulated`）或取得原版全国胜利（`has_global_flag = IAR_China_cpc_win`，`PRC_zhuxian.71`），即使 `PRC_TS_hold_days < 90`，也由 `PRC_TS_finish_4_fast` 完成任务 4。耐久奖励不变；**速胜奖励改为限时国家精神 `BH3_TS_PRC_juezhan_victory_blessing`：180 天内政治点数获取 +20%、稳定度 +10%**，不再发放已无用的策反解锁。

奖励（90 天坚守型）：“决战”的祝福——解锁内战策反敌军机制，可在内战初期便投入使用（速胜型改发限时政治点/稳定度加成，见上）：

- 新决议分类：PRC_TS_defection。
- 策反地方部队：
  - 75 政治点，冷却 90 天；
  - 要求同时控制 5 个要点州中的至少 3 个（内战初期即可满足）；
  - CHI 陆军 3% 转投 PRC，附带 10% 库存装备。
- 策反中央军：
  - 100 政治点，冷却 120 天；
  - 要求控制敦煌与榆林；
  - CHI 陆军 5% 转投 PRC。
- 全面起义：
  - 150 政治点，冷却 180 天；
  - 要求 CHI 投降进度 > 30%；
  - CHI 陆军 8% 转投 PRC，附带部分库存装备。

实现使用 transfer_units_fraction，而不是单纯数值减益。

> 当前实现注：三档策反仍与五个任务决议同在 `PRC_TS_challenge_group`，独立的 `PRC_TS_defection` 分类尚未拆分；见 [BH3_真我刻印_进度.md](BH3_真我刻印_进度.md)。

### 5. “远征”的挑战

开启：

- 已完成“决战”；
- PRC 已宣告建国或进入内战末期。

开启时立即解锁：

- 空军建设计划；
- 海军建设计划；
- 1941 年前全部海空军科技（一次性 `set_technology`）。

> **不再重复实现原版已有途径（第十二轮）**：台湾走原版 `PRC_Claiming_against_Japan_taiwan` 决议（`PRC_fang_yan_shi_jie` 解锁分类）→ `PRC_zhuxian.69/70`，7 天后 `transfer_state` 524/1114；反法西斯战争走原版 `PRC_fang_yan_shi_jie` → `PRC_ytzbjzz`（触发 `PRC_zhuxian.94`“加入世界反法西斯战争”）→ `PRC_sjrmdffxsdz`。此前自建的 `PRC_TS_reclaim_taiwan`、`PRC_TS_join_anti_fascist` 两个决议和对应解锁 flag 已删除。

完成：

- 空军建设计划达到 8 级（`PRC_TS_air_tier > 7`）；
- 海军建设计划达到 8 级（`PRC_TS_navy_tier > 7`）；
- 和平收回台湾：控制 524、1114（原版台湾声索决议/69、70 事件完成）；
- 参与世界反法西斯战争：`has_completed_focus = PRC_ytzbjzz`（原版“与同志并肩作战”，触发“加入世界反法西斯战争”）或 `PRC_sjrmdffxsdz`，或已对 GER/ITA 作战。

奖励：“远征”的祝福

1. 空军建设计划
   - 8 个阶段，每阶段 35 天；8 个阶段国家精神可叠加。
   - 数值参考 1941.7 五国空军加成（德/英/美/意/苏），作为后期大国空军中上水平；**八阶段累计：** 对空探测 +20%、最大速度 +15%、航程 +20%、训练经验 +30%、王牌产生 +30%、事故几率 -25%、任务经验 +20%、对空攻击 +30%、空中防御 +30%、机动 +25%、任务效率 +20%、制空权任务效率 +20%、制空权 +10%、密接支援任务效率 +25%、地面支援 +25%、对地攻击系数 +15%、对海任务效率 +15%、对海轰炸 +15%、对海瞄准 +15%、对地轰炸瞄准 +10%、战略轰炸 +20%、受损经验 -20%、夜间/恶劣天气惩罚 -20%。
   - 需要机场与航空工业条件（设计目标；当前尚未接入建筑前置）。
2. 海军建设计划
   - 8 个阶段，每阶段 35 天；
   - 获得海军国家精神：组织、攻击、防御、屏卫、登陆、护航等；
   - 需要海岸州、船坞、海军基地条件（设计目标；当前尚未接入建筑前置）。
3. 海空军专属制造商（MIO 设计团队）、军种顾问与总司令（第十二轮修订）
   - 空军、海军各 2 个制造商、2 个军种顾问（`air_chief`/`navy_chief`）、2 个总司令（`high_command`，带 air/navy `ledger`）；由对应建设计划阶段解锁。
   - 4 个制造商为 **新增 MIO 设计团队**（不再使用旧式 `designer = yes` idea）：用 `include` 采用**德国式数值模式**的 `IAR_*` trait 树（均衡的作战收益 + 产能/效率加成，不用美国式“高数值 + 高造价 debuff”）；含初始特质、装备加成、生产线加成和可研究的特质树，并仅 `allowed = { tag = PRC }`、`available = { PRC = { has_country_flag = <阶段解锁> } }`；不修改也不解锁原 PRC 的沈阳/哈尔滨/大连等原版 MIO。

| 阶段 | 空军奖励 | 海军奖励 |
|---|---|---|
| 1 | MIO「人民航空工业局」：战斗机/舰载战斗机（`IAR_plane_1_organiztion`，梅塞施密特式德国模板） | MIO「人民海军江南造船所」：主力舰/航母（`IAR_capital_1_organiztion`，德意志造船厂式德国模板） |
| 2 | 军种顾问「王弼」（`air_chief_reform_2`） | 军种顾问「张爱萍」（`navy_chief_maneuver_2`） |
| 3 | 总司令「徐深吉」（`air_air_superiority_2`） | 总司令「邓兆祥」（`navy_amphibious_assault_2`） |
| 4 | MIO「东北航空制造厂」：近距支援/海航轰炸（`IAR_cas_1_organiztion`，容克斯式德国模板） | MIO「人民海军大连造船厂」：屏卫舰（`IAR_screen_1_organiztion`，日耳曼尼亚造船厂式德国模板） |
| 5 | 军种顾问「刘善本」（`air_chief_safety_2`） | 军种顾问「林遵」（`navy_chief_decisive_battle_2`） |
| 6 | 总司令「聂凤智」（`air_close_air_support_2`） | 总司令「方强」（`navy_fleet_logistics_2`） |
| 7–8 | 只有空军精神升级 | 只有海军精神升级 |

> 第十二轮修订：原 `common/ideas/PRC_TS_air_navy_designers.txt` 中 4 个 legacy designer idea 已删除，改由 `common/military_industrial_organization/organizations/PRC_TS_air_navy_organizations.txt` 的 4 个 MIO 提供；数值直接继承 2026-12 重做后的德国式 `IAR_*` 模板（不是原版旧 designer 数值）。对应参考截图：梅塞施密特（`IAR_plane_1`）、容克斯（`IAR_cas_1`）、德意志造船厂（`IAR_capital_1`）、日耳曼尼亚造船厂（`IAR_screen_1`）。美国式模板（北美航空/纽波特纽斯/诺福克）偏高造价 debuff、依赖美国通用公司的专用产能 buff，不适合 PRC，未采用。

4. 和平收回台湾（原版）
   - 复用原版 `PRC_Claiming_against_Japan_taiwan` → `PRC_zhuxian.69/70`；不再新建决议；
   - 不通过战争，而是通过政治声索与同盟战后安排收回台湾。
5. 直接完成 1941 年前的全部海空军科技
   - 开启“远征”时一次性完成；
   - 用于快速起步海空建设。
6. 海军建设第 4 阶段解锁人民海军自研超级舰船科技
   - `BH3_TS_PRC_super_battleships_tech`
   - 解锁 `PRC_TS_ship_super_heavy_battery`（超级战列舰主炮）
   - 解锁 `PRC_TS_ship_deck_space_super_carrier`（航母装甲机库/飞行甲板）
   - 数值保持在英美同类模块区间内，不使用英美原样科技。
7. 参加世界反法西斯战争（原版）
   - 原版 `PRC_fang_yan_shi_jie` → `PRC_ytzbjzz` → `PRC_zhuxian.94` → `PRC_sjrmdffxsdz`；不再新建宣战决议；
   - 向同盟国派遣远征军（派遣校验尚未实现）；
   - 参与战后安排，而不是对日本反攻。

说明：

- 由于 JAP 已转向同盟一方，任务不包含任何“对日本全面反攻”条件；
- 海空建设用于提高 PRC 的国际地位与战后谈判筹码，而不是登陆日本。

## 七、互斥国策路线事件

当自动国策链遇到互斥节点时，暂停该成员的自动推进，弹出国家事件让玩家选择路线：

1. 土地政策路线
   - 触发点：刘少奇链完成 PRC_gfzftdggf 后
   - 选项 A：彻底土地革命（PRC_msdztd → PRC_pjfptd）
   - 选项 B：温和土地政策（PRC_whtdzc → PRC_jian_zu_jian_xi）
   - 路线选择后自动链按对应分支继续。

2. 军队建设路线
   - 触发点：三路线最终国策的**全部前置**完成后再弹出：`PRC_ji_xie_hua_gai_zhuang`、`PRC_zztkscyf`（装甲），`PRC_xdhbbbd` → `PRC_wssszzs`、`PRC_hchbbjs`（步兵），`PRC_xdhpbbd` → `PRC_cpc_army_pbxx`、`PRC_huo_pao_xian_dai_hua`（炮兵）。八项齐备后才由朱德链触发 `PRC_TS.2`。
   - 选项 A：装甲突破（PRC_zhuang_jia_tu_po，两前置已在事件前完成）
   - 选项 B：优势火力（PRC_you_shi_huo_li，两前置已在事件前完成）
   - 选项 C：血战到底（PRC_xue_zhan_dao_di，两前置已在事件前完成）
   - 三条最终路线两两互斥。选择只完成所选路线，随后立即推进 `PRC_xdhrmgmjd`（原版 OR 前置），再进入 §5.4 战时组。

3. 教育路线
   - 触发点：刘少奇链完成扫盲运动与解放劳苦大众后
   - 选项 A：群众教育（PRC_zxqzjy → 基层办学 → 工农夜校 → 劳动与知识）
   - 选项 B：正规义务教育（PRC_yi_wu_jiao_yu → 普及初等教育 → 师范教育 → 社会主义文化教育）
   - 两条路线互斥。

事件只在未选择路线时弹出一次；玩家选择后写入 PRC_TS_route_* 标记，自动链继续。

## 八、UI 与国策筛选（已实现 / 设计目标）

已实现：
- 核心圈图标复用 3800850717 的 PRC_ICF 图标集；核心圈专区按七列排版（见 §4）。
- 7 个成员筛选器：`FOCUS_FILTER_PRC_ZHOU`、`FOCUS_FILTER_PRC_LIU_BOCHENG`、`FOCUS_FILTER_PRC_ZHU_DE`、`FOCUS_FILTER_PRC_PENG_DEHUAI`、`FOCUS_FILTER_PRC_LIU_SHAOQI`、`FOCUS_FILTER_PRC_DENG_XIAOPING`、`FOCUS_FILTER_PRC_CHEN_YUN`。
- 7 个成员筛选器当前并集 **200** 个国策 = 成员自动链 **160**（162 次调用，去重后 160）+ 28 个核心圈专属国策（7 任命 + 21 个专属国策）+ 12 个非自动国策（5 个西部战略门控 + 4 个原事件节点 + 3 条军队路线）；§5.1 的 32 项开启前置仍不进入筛选器，也不挂自动锁定。未覆盖的 53 项 = 32 项前置 + 13 项已释放的玩家政治线 + 4 个玩家/事件根 + 3 个不可达旧互斥枝 + 1 个核心圈根。
- 专属国策与核心圈精神有中英文名称/描述：21 个专属国策按成员特色命名，说明写有顺序计时、精神升级，以及第 3 个专属国策的专长；全部 21 个国策名及 7 个专长均有中英文 key。

尚未实现（设计目标，不是当前功能）：
- 成员肖像、核心圈 inlay 面板、全成员集中式当前阶段/自动链目标列表（单个专属国策与当前普通国策的点击提示/剩余天数已通过 tooltip 实现）；
- 决战阶段高亮策反决议；
- 远征阶段显示空军/海军计划与台湾声索进度。

## 九、实现位置

全部放在 `compat/BH3_TrueSelf`：

- `common/national_focus/prc.txt`（核心圈根国策 + 28 个核心圈专属国策 + 成员链筛选与锁定）
- `common/decisions/PRC_TS_challenges.txt`
- `common/scripted_effects/PRC_TS_effects.txt`
- `common/scripted_triggers/PRC_TS_triggers.txt`
- `common/on_actions/BH3_TS_on_actions.txt`
- `events/PRC_TS_events.txt`
- `common/ideas/PRC_TS_blessings.txt`、`common/ideas/PRC_TS_circle_ideas.txt`（21 个核心圈成员精神 + 7 个第 3 专属国策专长精神）
- `common/military_industrial_organization/organizations/PRC_TS_air_navy_organizations.txt`（4 个专属 MIO 设计团队）
- `common/characters/PRC_TS_air_navy_characters.txt`（8 个专属军种顾问/总司令）
- `common/technologies/PRC_TS_naval_super.txt`
- `common/units/equipment/modules/PRC_TS_super_ships.txt`
- `interface/PRC_TS_core.gfx`
- `localisation/simp_chinese/PRC_TS_l_simp_chinese.yml`、`localisation/english/PRC_TS_l_english.yml`

不改主 mod，不改 帝国雄心 的 PRC 国策文件。验证状态、未实现清单和下一步统一见 [BH3_真我刻印_进度.md](BH3_真我刻印_进度.md)；实现细节见 [BH3_真我刻印_实现记录.md](BH3_真我刻印_实现记录.md)。

## 十、已确认的既有决策

以下为已写入当前设计并实现的决策，不再作为待确认项：

1. 政治线关键节点：`PRC_zyzzjkdhy`（中央政治局扩大会议）/ `PRC_mzddld`（新的领导集体）/ `PRC_zheng_feng_yun_dong`（整风运动）。
2. 五个任务名（按顺序）：“星火”/“整风”/“经营”/“决战”/“远征”。
3. 核心圈成员与席位：周恩来、刘伯承、朱德、彭德怀、刘少奇、邓小平、陈云。
4. “决战”要点州：622 敦煌 / 1041 成都 / 746 鄂尔多斯 / 1046 榆林 / 283 甘肃；任意 3 个持续 90 天。
5. “远征”完成条件：空军 8 级 + 海军 8 级 + 和平收回台湾 + 参与反法西斯战争。
6. 三档策反比例：3% / 5% / 8%。
7. 32 项核心圈开启前置只作开启门槛，不属于任何成员链；成员链从开启后的后续国策开始。
8. 两组后期国策按原树分支整线归属：东方红后续组交周恩来/刘少奇/邓小平；战时组交彭德怀/刘伯承/朱德。两组共 36 项（东方红 14 + 战时 22）；除战时根由事件完成外，35 项作为自动目标（其中 `PRC_ggxmzzyjj` 原已在旧链，实际净新增 34 项）。
9. 第四轮新增：32 项之外的 79 个漏项按主题补入 73 个；周恩来改接右下情报、外交、对外扩张，原右上政治线 13 项回归玩家；五个扩张国策改为 `PRC_TS_westward_group` 决议门控；自动目标 160、筛选器并集 200。
