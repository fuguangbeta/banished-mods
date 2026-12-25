# Banished 功能模组合集 v1.5.2 · *Banished Mod Collection v1.5.2*

[![版本](https://img.shields.io/github/v/release/fuguangbeta/banished-mods?label=%E7%89%88%E6%9C%AC&color=blue)](https://github.com/fuguangbeta/banished-mods/releases) ![游戏](https://img.shields.io/badge/%E6%B8%B8%E6%88%8F-Banished%201.0.7%20%28170910%29-8B5A2B) ![平台](https://img.shields.io/badge/%E5%B9%B3%E5%8F%B0-Windows-0078D4) [![许可](https://img.shields.io/github/license/fuguangbeta/banished-mods?label=%E8%AE%B8%E5%8F%AF)](https://github.com/fuguangbeta/banished-mods/blob/main/LICENSE) [![Star](https://img.shields.io/github/stars/fuguangbeta/banished-mods?label=Star&color=yellow)](https://github.com/fuguangbeta/banished-mods/stargazers) [![总下载](https://img.shields.io/github/downloads/fuguangbeta/banished-mods/total?label=%E6%80%BB%E4%B8%8B%E8%BD%BD&color=2ea44f)](https://github.com/fuguangbeta/banished-mods/releases)

适用于 Banished 1.0.7（build 170910）。20 个 `.pkm` 文件，16 个功能。

For Banished 1.0.7 (build 170910). 20 `.pkm` files, 16 features.

## 下载 · *Download*

- 最新版：[v1.5.2](https://github.com/fuguangbeta/banished-mods/releases/latest) → `Banished-DSH-Mods-v1.5.2.zip`
- 网盘：[百度网盘](https://pan.baidu.com/s/1wrqg_M5ldFpFARPfJH3anA)（提取码 `bmod`）

- Latest: [v1.5.2](https://github.com/fuguangbeta/banished-mods/releases/latest) → `Banished-DSH-Mods-v1.5.2.zip`
- Mirror: [Baidu Netdisk](https://pan.baidu.com/s/1wrqg_M5ldFpFARPfJH3anA) (code `bmod`)

## 安装 · *Installation*

1. 把 `模组_Mods` 里的 `.pkm` 复制到 `<游戏目录>\WinData\`
2. 运行 `工具_Tools\疾病频率补丁_ExePatch\打补丁_Patch.bat`

第 2 步改的是游戏主程序。不装的话，疾病频率与第 3 节不符：人口越多病越密（原版公式带人口因子）。补丁可一键还原，不影响存档。卸载只需删除对应的 `.pkm`。

1. Copy the `.pkm` files from `模组_Mods` into `<game folder>\WinData\`
2. Run `工具_Tools\疾病频率补丁_ExePatch\打补丁_Patch.bat`

Step 2 patches the game executable. Without it, disease frequency does not match section 3: outbreaks get denser as population grows (the vanilla formula scales with population). The patch is reversible and does not touch saves. To uninstall a mod, delete its `.pkm`.

## 1. 内容 · *Contents*

| 文件 File | 改动 Change |
|---|---|
| `citizen_all.pkm` | 速度、疾病、御寒 · speed, disease, cold resistance |
| `citizen_speed_disease.pkm` | 速度 + 疾病 · speed + disease |
| `citizen_speed_warmth.pkm` | 速度 + 御寒 · speed + cold resistance |
| `citizen_speed.pkm` | 仅速度 · speed only |
| `citizen_disease_warmth.pkm` | 疾病 + 御寒 · disease + cold resistance |
| `citizen_disease.pkm` | 仅疾病 · disease only |
| `citizen_warmth.pkm` | 仅御寒 · cold resistance only |
| `fishdockradius.pkm` | 渔场作业范围变大 · wider fishing dock range |
| `herbregrow.pkm` | 草药只由林木生成，收获更快 · herbs regrow from forest only, faster harvest |
| `hospitalcapacity.pkm` | 医院收治人数 30 → 60 · hospital patients 30 → 60 |
| `infinitemine.pkm` | 矿井与采石场永不枯竭 · mines and quarries never deplete |
| `limit8digit.pkm` | 资源输入框支持 8 位数 · resource input accepts 8 digits |
| `pasture2x.pkm` | 牧场每头牲畜占地减半 · half the land per head of pasture |
| `schoolcapacity.pkm` | 学校容纳学生 20 → 40 · school students 20 → 40 |
| `storage10x.pkm` | 谷仓、堆料场、市场、贸易站、手推车容量 ×10 · storage capacity ×10 |
| `tombstonehalf.pkm` | 墓碑留存 60 → 30 个月（±6）· tombstone lifetime 60 → 30 months |
| `tooldurability.pkm` | 铁质工具 100 → 200，钢制 200 → 400 · iron tools 100 → 200, steel 200 → 400 |
| `tunneloptimize.pkm` | 拆掉的隧道可原位重建 · demolished tunnels can be rebuilt in place |
| `weather.pkm` | 四季湿度与日照差异加大 · stronger seasonal humidity and sunlight |
| `terratools.pkm` | 地形抬高、降低、整平，各 1 格 · raise, lower, flatten terrain by 1 tile |

## 2. 市民体质 · *Citizen Constitution*

7 个文件只能装一个。三项都关 = 七个都不放，等于原版。

Install exactly one of the seven. Leaving all seven out restores vanilla behaviour.

| 文件 File | 速度 Speed | 疾病 Disease | 御寒 Cold |
|---|---|---|---|
| `citizen_all` | ✔ | ✔ | ✔ |
| `citizen_speed_disease` | ✔ | ✔ | — |
| `citizen_speed_warmth` | ✔ | — | ✔ |
| `citizen_speed` | ✔ | — | — |
| `citizen_disease_warmth` | — | ✔ | ✔ |
| `citizen_disease` | — | ✔ | — |
| `citizen_warmth` | — | — | ✔ |

含「疾病」的 4 个变体用 4.99 / 0.1 / 1.0（健康 9 成 = 9 年）；不含疾病的 3 个保持原版 20 / 1（健康 9 成约 36 年）。

The four variants that include disease use 4.99 / 0.1 / 1.0 (9 years at 90% health); the other three keep vanilla 20 / 1 (about 36 years at 90% health).

三项修改的是同一份数据（`Template/Citizen.rsc`）。引擎只保留最后加载的一份，模组列表会把改动同一文件的两个包标为冲突，所以按组合预先做好。

All three live in the same resource (`Template/Citizen.rsc`). The engine keeps one copy, and the mod list flags any two packages touching that file as conflicting, so the combinations ship as separate files.

| 项 Item | 改动 Change |
|---|---|
| 行走速度 Walk speed | 野外 0.67、道路 1.34、石板路 1.67（原版 0.75 / 1.2 / 1.4）· 0.67 off-road, 1.34 dirt road, 1.67 stone road (vanilla 0.75 / 1.2 / 1.4) |
| 受寒 Cold gain | 无衣 12、普通衣物 6、冬季大衣 3（原版 12 / 8 / 5）· 12 / 6 / 3 per month (vanilla 12 / 8 / 5) |
| 疾病 Disease | 见第 3 节 · see section 3 |

## 3. 疾病 · *Disease*

### 发生频率 · *Outbreak frequency*

每个市民每帧按自身健康度抽签一次。频率与人口无关（依赖第 4 节的补丁）；与游戏倍速无关是原版机制。

Each citizen rolls once per frame against their own health. Frequency is independent of population (relies on the patch in section 4); independence from game speed is vanilla behaviour.

| 平均健康 Avg health | 间隔 Interval |
|---|---|
| 10/10（满 · full） | 不发病 · never self-triggered |
| 9/10 | 9 年 · years |
| 8/10 | 8 年 |
| 7/10 | 7 年 |
| 6/10 | 6 年 |
| 5/10 | 5 年 |
| 4/10 | 4 年 |
| 3/10 | 3 年 |
| 2/10 | 2 年 |
| 1/10 | 1.2 年 |
| 0/10 | 0.2 年 |

健康满格的市民不会自行发病，但可以被传染。

Full-health citizens never start an outbreak themselves; they can still be infected.

### 病种参数 · *Disease parameters*

每次爆发按权重抽一种病，权重合计 566。

Each outbreak picks one disease by weight; weights sum to 566.

| 疾病 Disease | 权重 Weight | 占比 Share | 死亡率 Death | 传播率 Transmission | 半径 Radius |
|---|---|---|---|---|---|
| 流感 Influenza | 100 | 17.7% | 1/75 | 72% | 8 |
| 腮腺炎 Mumps | 90 | 15.9% | 1/52 | 60% | 8 |
| 白喉 Diptheria | 80 | 14.1% | 1/120 | 66% | 8 |
| 痢疾 Dystentery | 80 | 14.1% | 1/38 | 66% | 8 |
| 黄热病 YellowFever | 60 | 10.6% | 1/30 | 78% | 8 |
| 猩红热 ScarletFever | 50 | 8.8% | 1/22 | 84% | 8 |
| 斑疹伤寒 Typhus | 40 | 7.1% | 1/18 | 90% | 8 |
| 麻疹 Measles | 30 | 5.3% | 1/15 | 90% | 8 |
| 肺结核 Tuberculosis | 20 | 3.5% | 1/12 | 95% | 8 |
| 天花 SmallPox | 10 | 1.8% | 1/8 | 95% | 8 |
| 霍乱 Cholera | 5 | 0.9% | 1/6 | 95% | 12 |
| 瘟疫 Plague | 1 | 0.2% | 1/4 | 95% | 12 |

传播每 0.25 个月（7.5 天）对半径内的人尝试一次。

Transmission is attempted every 0.25 months (7.5 days) against everyone within the radius.

## 4. 可执行文件补丁 · *Executable Patches*

两个补丁互不重叠，可只装一个，也可都装，安装顺序不限。

The two patches are byte-disjoint; install either, both, or in any order.

| 补丁 Patch | 改动 Change | 不装的影响 Without it |
|---|---|---|
| 疾病频率补丁 Disease frequency | 分母改用实际市民数；去掉第二层健康因子（只按本人当前健康度插值）；读档瞬间的时间上限 5 秒；满健康跳过抽签 · denominator uses actual citizen count; second health layer removed (interpolate on the citizen's own current health only); time capped at 5 s right after loading; full-health skipped | 频率随人口上升；历史健康因子会把间隔拉偏 · frequency scales with population; the historical health factor skews the interval |
| 资源上限补丁 Resource limit | 资源上限 999999 → 99999999，贸易数量 9999 → 99999 · resource cap 999999 → 99999999, trade quantity 9999 → 99999 | 资源上限停在 999999 · cap stays at 999999 |

都只适用于 1.0.7 build 170910，逐字节校验，装前自动备份，可单独还原。

Both target 1.0.7 build 170910 only, verify every byte before writing, back up automatically, and restore independently.

## 5. 工具 · *Tools*

| 工具 Tool | 用途 Purpose |
|---|---|
| `工具_Tools\模组开关_ModSwitch.bat` | 输入编号开关模组（改文件后缀，不删文件）· toggle mods by number (renames, never deletes) |
| `工具_Tools\疾病频率补丁_ExePatch\` | 安装、查看状态、还原疾病频率补丁 · install, inspect, restore the disease patch |
| `工具_Tools\资源上限补丁_ExePatch\` | 安装、查看状态、还原资源上限补丁 · install, inspect, restore the resource patch |

行走速度、疾病、御寒在开关器里是三个独立开关，程序按组合自动选对应的 `citizen_*` 文件。开关模组后需重启游戏。

In the switch tool, speed, disease and cold resistance are three independent toggles; the tool picks the matching `citizen_*` file. Restart the game after switching.

## 6. 兼容性 · *Compatibility*

- 改动同一份游戏数据的模组互相冲突。同一时间只装一个 `citizen_*`。
  Mods that touch the same game data conflict; install only one `citizen_*` at a time.
- 模组只对安装后新建的对象生效。已建成的谷仓不会变大，已生成的墓碑不会提前消失。
  Mods apply only to objects created after installation. Existing barns do not grow, existing tombstones do not expire early.
- 存档格式不变，旧存档可读；移除模组后存档照常运行。
  Save format is unchanged; existing saves load, and keep working after mods are removed.
- 12 种疾病的参数包含在 `citizen_*` 里，关掉疾病开关时一并回到原版。
  The 12 disease parameter sets ship inside `citizen_*` and revert to vanilla when the disease toggle is off.
