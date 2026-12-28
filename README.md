<div align="center">

![Redline 汽车声浪与排气全面重制](images/1-banner.jpg)

# Redline 套件 · 汽车声浪与排气全面重制

**让你的改装，听起来终于像你的改装。**<br>
为 GTA VI 故事模式打造的引擎声浪、涡轮增压、机械增压、排气回火、火焰与降档补油模组。基于实车数据调校，并随车辆改装件实时变化。

**149 款引擎声浪配置** · **8 款纯电与混动配置** · **7,597 个音频采样** · **20 项独立开关** · **7 项音量控制**

**简体中文** · [English](README.en.md)

[**Redline Manager（Windows）**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-Manager-1.0.4.exe) · [**下载 Redline 1.0.9 · 完整安装包**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-FULL.zip) · [**从完整版 1.0.8 更新**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-UPDATE-from-1.0.8.zip) · [**观看演示视频**](https://youtu.be/r12GhWq3ho4) · [**加入 Discord**](https://discord.gg/Pkmt8JjHfd) · [安装](#安装) · [从源码构建（简体中文分支）](#从源码构建简体中文分支) · [常见问题排查](#常见问题排查) · [各部件作用](#各部件作用) · [如何触发效果](#如何触发效果) · [支持车型列表](#引擎声浪配置)

</div>

**首次使用 Redline？** 请使用管理器或完整安装包 ZIP，无需先安装任何旧版本。

## 1.0.9 新特性

- **Annis Elegy（R34）：** 全系排气统一启用改良版 OFLU R34 引擎声浪配置，覆盖怠速、全油门、收油与降档补油（基于 OFLU 录音调校，并非原厂实录 RB26）。
- **音量混音控制：** 新增 1 项 **Redline 总音量** 及 6 项分轨音量——**引擎与启动**、**玩家回火**、**涡轮起压**、**机械增压**、**泄压与颤音**、**降档补油**，且不影响 GTA 游戏原版音频。
- **排气高温红热与高温排气烟雾** 现改为锚定排气尾口实际位置（不再漂浮在车尾后方），两项效果各自拥有独立开关，均需保持**排气火焰**开启。
- **Redline Manager 1.0.4** 支持安装、更新与修复 1.0.9，保留自定义设置，支持一键重置音量，并新增启动时自动检查更新与问题报告导出功能。

## 引擎声浪重制 · 第一阶段（源自 1.0.8）

11 款车型获得全新引擎声浪重制，涵盖怠速、全油门、换挡与收油。欢迎分别在原厂和改装状态下体验，并反馈哪些值得保留、哪些还需继续打磨。

### 优先体验这五款主力重制

| 游戏车型 | 现实原型与级别 | 主要音源来源 | Redline 调校说明 |
|---|---|---|---|
| Gauntlet Hellfire | Challenger Demon，肌肉车 | 改良版 Forza RST / Sash | **Redline 调校**机械增压混音与按排气区分的引擎声线 |
| Sugoi | Civic Type R，钢炮 | 改良版 No Hesi FL5 Adro K20C1 | **Redline 调校**轻油门质感，高转融合 Forza RST FK8 |
| Tailgater S | Audi RS3，性能轿车 | 改良版 Forza RST EA855 | **Redline 调校**五缸转速区间、启动声与车内平衡 |
| APOC（zion2） | BMW M6，双门跑车 | 改良版 No Hesi E60 M5 S85 | **Redline 调校** V10 加速拉转，搭配 Forza Sash S85 怠速 |
| Dubsta | Mercedes-AMG G63，SUV | 改良版 Forza RST M177 | **Redline 调校** V8 混音，搭配 Forza Sash 辅助层 |

### 体验这六款实验性配置

| 游戏车型 | 现实原型与级别 | 主要音源来源 | Redline 调校说明 |
|---|---|---|---|
| Tempesta | Huracán，V10 超跑 | 改良版 Forza Horizon 6 RST | **Redline 调校**怠速、V10 转速区间与收油过渡 |
| Vitello | Aventador SVJ，V12 超跑 | 改良版 No Hesi SVJ 63 | **Redline 调校**半油门、V12 拉转与滑行混音 |
| Comet S2 | Porsche 992 GT3 RS，跑车 | 改良版 No Hesi GT3 RS | **Redline 调校**车内与车外采样及车窗开合过渡 |
| Dominator GT | Mustang GT，肌肉车 | 改良版 No Hesi Terminator 与 GTD | **Redline 调校**加速段融合 Forza RST Coyote 怠速与滑行 |
| Itali RSX | Ferrari SF90，超跑 | 改良版 Forza RST | **Redline 调校**负载过渡与换挡衔接 |
| Vigero ZX | Camaro ZL1，肌肉车 | 改良版 Dark Horse Camaro / GM，叠加 No Hesi 层 | **Redline 调校**拉转、3–4 阶凸轮怠速与 Demon 风格增压响应 |

以上六款实验性车型已包含在同一下载包中，作者特别期待社区反馈以指导后续重制。表中引擎名代表声浪目标，部分采用了相近结构的供体音源；其余车型继续沿用原有声浪配置。

## 基于实车数据打造

- **实测超过 1,000 段真实车辆录音**，其中 270 余段直接参与最终声浪塑形。
- **涵盖单缸到 W16。** 严格建模气缸布局与点火顺序——十字曲轴 V8、水平对置六缸与直列四缸的点火特性截然不同，声浪构建方式也各不相同。
- **启动、怠速与换挡同样匹配实车**，而不只调校全油门声浪。
- **随你的驾驶状态实时响应。** 转速、油门开度、排气温度、挡位变化与视角切换都会改变你听到的声音。
- **随你的改装配置实时响应。** 更换部件后，车辆声浪会随之变化。

![基于实车数据打造](images/9-real-numbers.jpg)

## 主要功能

| | |
|---|---|
| **引擎声浪** | 每款支持车型均有独立配置，涵盖启动、怠速、加速与收油。车内隔音浑厚，车外通透开放。 |
| **涡轮增压** | 包含涡轮起压、哨音、泄压阀声与松油颤音。 |
| **机械增压** | 随转速攀升的机械增压啸叫。 |
| **排气系统** | 收油、换挡与断油时的回火及连发爆裂声，并伴随尾喉喷火。四缸、六缸与 V8 各有专属回火特性。 |
| **弹射起步回火** | 拉住手刹轰油门时触发连续快射回火。 |
| **降档补油** | 可选的降档补油轰油音效。默认关闭，可在菜单中手动开启。 |
| **交通车辆** | 周围装有对应排气的交通车辆同样会发出回火声。 |

![弹射起步火焰侧面视角](images/2-flames-side.jpg)

## 各部件作用

Redline 会实时读取当前车辆安装的改装件。更改改装，声浪随之变化。

| 改装部件 | 带来的变化 |
|---|---|
| **顶级排气（列表最后一项）** | 启用排气回火、火焰，以及支持车型的降档补油轰油。**未安装顶级排气时，上述效果均不会触发。** |
| **其他排气** | 改变许多车型的引擎音色。 |
| **引擎升级** | 决定排气回火的冲击力度与火焰大小。 |
| **涡轮增压** | 增加涡轮起压、哨音、泄压阀声与松油颤音。 |
| **机械增压或引擎盖鼓风机** | 增加机械增压啸叫。 |

### 引擎升级等级对照

| 等级 | 回火力度 | 火焰尺寸 | 断油回火 |
|---|---|---|---|
| 原厂（Stock） | 55% | 小 | 单发回火 |
| 1 级 | 65% | 小 | 单发回火 |
| 2 级 | 80% | **开始出现大型排气火焰** | **完整连发** |
| 3 级 | 90% | 更大 | 完整连发 |
| 4 级 | 100% | **最大** | 完整连发 |

> **完整体验搭配：** 顶级排气 + 4 级引擎升级 + 涡轮增压或机械增压。

![打开发动机盖后的引擎舱](images/4-engine-bay.jpg)

## 如何触发效果

请先安装**顶级排气**。涡轮松油颤音仅需安装涡轮增压。

| 想要的效果 | 操作方式 |
|---|---|
| **收油回火** | 拉高转速后松开油门。 |
| **弹射起步回火** | 停车，按住手刹并踩下油门。 |
| **大型排气火焰** | 引擎 2 级或以上，激烈驾驶数秒后完全松开油门。 |
| **断油连发回火** | 踩住油门维持在断油转速区间。 |
| **降档补油轰油** | 在菜单中开启**降档补油轰油**，然后高速减速让车辆自动降档。 |
| **涡轮松油颤音** | 建立增压压力后松开油门。 |

手刹按键在键盘上为 **Space**，在手柄上为 **A** / **Cross**。回火之间特意留有间隔，因此并非每次收油都会触发。

![黑色 G35 车尾怠速](images/6-g35.jpg)

## 安装

[**下载 Redline Manager 1.0.4（Windows x64）**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-Manager-1.0.4.exe)（可选，未签名，需要 .NET Framework 4.8）。它会自动从本仓库下载 Redline、校验每个文件、先做备份并保留你的设置。VISE 需单独安装。管理器 1.0.0 和 1.0.1 不兼容本版本。

Manager 1.0.4 在打开时会自动检查更新（底部也提供手动检查）。旧版管理器无法自更新，请手动下载一次 1.0.4。当有新版管理器发布时，关闭游戏、选择游戏目录并点击 **Update & restart** 即可完成自更新（请将管理器放在下载或文档等常规目录中以便替换自身）。在 **Help & logs** 中还可生成本地问题报告供排查使用，日志绝不会自动上传。如果已经安装 Redline 1.0.9，则无需重复安装。

### 手动下载

[**下载 Redline 1.0.9 · 完整安装包**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-FULL.zip)（758 MB）：适用于首次安装、旧版本升级、音频缺失或不确定当前环境状态的情况，包含全部历史更新。

[**从完整版 1.0.8 更新**](https://github.com/ywsav/redline-suite/releases/download/v1.0.9/Redline-1.0.9-UPDATE-from-1.0.8.zip)（6.3 MB）：仅适用于已完整安装 1.0.8 的环境，不会覆盖 `Spool.ini`。

**请二选一。** 需另行准备 GTA VI Build 1.0.2.1（离线故事模式）与 VISE。GitHub 自动生成的源代码压缩包不包含音频库。

### 安装步骤

1. 关闭游戏并备份现有的 Redline 文件。
2. 通过最新 `vise.log` 确认正在使用的运行器目录（LMB 通常为 `bin` 文件夹）。
3. 使用管理器选择该目录，或直接将压缩包中的 `scripts` 与 `plugins` 文件夹复制到该目录，选择合并文件夹并替换旧版 Redline 文件。如果你修改过 `plugins/Spool.ini`，请保留自定义版本。
4. 启动游戏，打开 **暂停菜单 > VISE Plugins > Redline Suite** 或 **VISE > Extensions & Custom Menus > Redline 套件**。恢复游戏即可保存设置。
5. 检查最新 `vise.log`，确认出现 **`[Redline] Suite 1.0.9 ready`** 及 **`EngineTone 5351/5351, Overrun 2246/2246`**。

## 从源码构建（简体中文分支）

本分支（`feature/zh-cn`，已同步上游 `v1.0.9` + Manager 1.0.4）包含完整简体中文界面、原生暂停菜单 CJK 渲染（含排气热效与音量混音滑条）以及构建/安装脚本（`CMakeLists.txt` 与 `tools/install.ps1`）。音频文件（`scripts/EngineToneAudio` 的 5,351 个 WAV + 13 个 `.bin` 与 `scripts/OverrunAudio` 的 2,246 个 WAV）不包含在源码仓库中，需从 `Redline-1.0.9-FULL.zip` 获取。

需要安装 Visual Studio（MSVC C++20）与 CMake，以及 VISE SDK 头文件目录（默认 `F:\GTA_6\mods-source\VISE\sdk\include`）：

```powershell
# 配置并编译中文版 Spool.asi 与 EngineToneMotion.asi（Release x64）
cmake -S . -B build -G "Visual Studio 18 2026" -A x64 -DVISE_SDK_INCLUDE_DIR="F:\GTA_6\mods-source\VISE\sdk\include"
cmake --build build --config Release

# 部署中文版编译产物与中文脚本到游戏运行器目录（默认保留已有自定义 plugins/Spool.ini）
powershell -ExecutionPolicy Bypass -File .\tools\install.ps1
```

- 编译产物：`build\plugins\Spool.asi`、`build\plugins\EngineToneMotion.asi`（同步覆盖仓库 `plugins\` 中的对应文件）。
- 安装脚本会部署中文版 `plugins\Spool.asi`、`plugins\EngineToneMotion.asi`、`plugins\Spool.ini` 与 `scripts\Redline.luau`、`scripts\EngineTone.luau`、`scripts\Overrun.luau`，不会删除现有音频库或用户数据；并会检查 1.0.9 音频库完整性（若当前仍为 1.0.7 音频包会给出清晰警告而非中断部署）；如需强制覆盖 `Spool.ini` 可传入 `-ForceIni`。

## 1.0.8 的其他更新内容

- **排气高温热效：** 持续高转、弹射起步、轮胎空转与激烈驾驶会让尾喉逐渐烧红，随后自然冷却。
- **高温排气烟雾：** 启用新的烟雾特效，消除了此前 Demon 测试中重复出现嘶嘶声的问题。
- **涡轮泄压触发：** 现需建立有效增压并配合收油或行驶中换挡才会触发；原地撞断油不再误触发换挡泄压。
- **额外实验特性（测试较少）：** 路人对改装车的反应、配色火焰与氮气特效。驻车轰油对决（`REV_BATTLES`）、停放车辆警报（`PARKED_ALARMS`）及通缉升级均默认关闭。
- 操控物理与换挡时机保持原版不变。

更早版本的更新记录请参阅 [Releases 页面](https://github.com/ywsav/redline-suite/releases)。

## 兼容性与已知问题

- **已测试环境：** Elegy 街道排气在 VIctory Bogdy 3.2.0 Deluxe + VISE 1.2.0 下实测通过。
- **仍需社区反馈：** Elegy 其余排气、VODKA RDNA 播放表现、混音平衡、其他车型的红热与烟雾定位及帧率表现；常规 VODKA、LMB 与其他运行器暂未完整验证。
- 部分 LMB 玩家仍可能遇到引擎声浪失真，本次更新暂未声明彻底修复该问题。
- 共享的 `VISE Plugins` 列表可能忽略手柄输入，请在该列表中使用方向键、Enter 和 Esc。
- Phoenix 安装侧排气管时，火焰仍可能从车尾喷出。
- 本发布仅面向 Windows，暂无原生 Linux 版本。

## 菜单说明

打开 **暂停菜单 > VISE Plugins > Redline Suite** 或 **VISE > Extensions & Custom Menus > Redline 套件**。两个入口共享同一份已保存的设置。通过暂停菜单进入无需按下 Insert 键。

> 注：在共享的 `VISE Plugins` 列表中，受限于宿主绘制接口，菜单项名称仍显示为 ASCII 品牌名 **`Redline Suite`**；进入 Redline 面板后与 `VISE` 扩展菜单内均为完整简体中文。

在部分手柄上，共享的 `VISE Plugins` 列表可能会忽略方向键、确认或返回操作，此时请在该列表中使用键盘方向键、Enter 和 Esc。进入 Redline 套件菜单后，可使用十字键或左摇杆移动、Cross/A 选择、Circle/B 返回。恢复游戏即可保存修改。

**降档补油轰油**与**电车进气声**默认关闭。**自动**模式在检测到 KZIOX 或 Backfire.asi 时会暂挂重叠效果。两个菜单都会保留你的已保存选择。

| 排气与热效 | 传动与引擎 | 强制进气 |
|---|---|---|
| 弹射起步回火 | 降档补油轰油 | 涡轮哨音与起压 |
| 收油回火与偏时点火 | 引擎运转声浪 | 泄压阀声 |
| 换挡回火 | 引擎启动声浪 | 涡轮松油颤音 |
| 断油回火 | 收油与换挡声浪细节 | 机械增压啸叫 |
| 排气低频咕噜声 | 电机声浪 | |
| 排气火焰 | 电车进气声 | |
| 排气高温红热 | | |
| 高温排气烟雾 | | |
| 大型排气火焰 | | |
| 交通车辆回火 | | |

此外还提供**启用 Redline**总开关、**音量混音**（7 项）、**排气兼容模式**切换（`自动` / `共享` / `完整`，共享生效时标记为`(共享中)`）以及**恢复默认设置**。

## 音量混音控制

打开 **暂停菜单 > VISE Plugins > Redline Suite**，选中任意音量项后按**左 / 右方向键**以 10% 为步长调节，按**确认键**可一键恢复至 100%。在 `VISE` 扩展菜单中，点击对应音量项会按 10% 递减并在静音后循环回 100%。恢复游戏即可听到调整后的效果。

觉得车辆太吵？建议先将**引擎与启动**调至 **80%**。**降档补油**需先开启对应开关才能听到。

![夜间停靠的蓝色敞篷车](images/5-carrera.jpg)

## 引擎声浪配置

每项配置均以真实引擎为原型建模。绝大多数基于实车测量数据构建；1.0.8 重制的 11 款车型及 Annis Elegy 使用经授权编辑的录音，署名详见[音频素材鸣谢](#音频素材鸣谢)。本模组与任何汽车制造商均无关联。

<details>
<summary><b>查看全部 149 款配置</b></summary>

300C 5.7 · 442 400 · 718 Cayman S · A7 55 TFSI · Accord J35 · AE86 4A-GE · Aristo V300 · Aventador SV · Baja 1600 · Bronco 2.7 · Bronco 302 · Buggy 1600 · C10 350 · C20 454 · C7 Stingray · C8 · California 4.3 · Camry 3.0 1MZ-FE · Caravan 3.6 · Carrera 3.2 · Carrera S · Challenger 440 · Charger 392 · Charger RT 5.7 · Chevelle 350 · Civic Type R · Comet 170 · Continental 430 · Continental GT W12 · Cougar 289 · Crew Chief 3.6 · Crown Victoria 272 · Crown Victoria 4.6 · Crown Victoria 98 · CRX Si 1.5 · CTS-V · Cullinan · Cummins 5.9 CR · Cummins 6.7 · Dawn V12 · Daytona Coupe 289 · Demon · Deuce flathead · Diablo 5.7 · Divo W16 · Durango 5.9 · Durango SRT 392 · E63 AMG W212 · E63 S · Eclipse GS-T · Eclipse GT 6G75 · Econoline 5.4 · El Camino 350 · Eldorado 390 · Eldorado 425 · Escalade ESV · Expedition 3.5 · Explorer Sport 3.5 · Explorer XLT 4.0 · Express 5.7 · Express 6.0 · F100 Y-block 272 · F150 Raptor 3.5 · F250 390 FE · F250 6.7 · F512 M · F650 6.7 · Firebird 400 · Fleetwood HT4100 · FR36 · G63 AMG · GLS 550 · H1 6.2 diesel · Hilux 22R · Huracan · Impala 305 · Impala SS LT1 · IS300 2JZ-GE · Javelin 401 · Jetta 1.4 TSI · K10 350 · Kingswood 400 · M2 · M3 E30 S14 · M6 S85 · Macan Turbo 2.9 · Malibu 305 · Mark VIII 4.6 · Maxi 360 · McLaren Senna · Mercury flathead · Mustang 289 · Mustang Baja 289 · Mustang GT · Mustang GT S197 · Navigator L · Ninja ZX10R · Nova 350 · Panigale V4 · Patrol TB42 · Power Stroke 6.7 · Q45 VK45DE · R nineT boxer · R32 GT-R · Ram 1500 HEMI · Ram 5.9 · Ram 5.9 12V · Ranchero 351C · Range Rover P530 · Range Rover Sport 5.0 · Ranger 2.3 · Raptor 700 · RAV4 2.5 · RC F · Reatta 3800 · Regal 2.0T · Riviera 425 · Road King 107 · RS3 · RS5 · S10 2.8 · Scrambler 258 · Seville STS 4.6 · SF90 Stradale · Silverado 5.3 · Skylark 3300 · Sonic 1.4T · Southwind 454 · Sport Trac 4.6 · Sting Ray 327 · Stratus 2.7 · Suburban 5.3 · Suburban LTZ · SVT Cobra R · Taurus 3.5 · Tradesman 318 · Trans Am 305 · Transit 3.5 EB · Transit 3.7 · Tundra 5.7 · Urus · Viper · WR450F · Wrangler JK · X5 M · XE SV Project 8 · YZ450F · Zerouno V10 · ZL1

</details>

## 常见问题排查

| 问题现象 | 解决办法 |
|---|---|
| 大多数车辆没有自定义声浪 | 请将 `Redline-1.0.9-FULL.zip` 直接安装到你当前正在使用的运行器目录中。 |
| 菜单中找不到 Redline | 确认 `Redline.luau` 直接位于 `scripts` 文件夹内（不要多套一层目录），且复制到了你实际启动游戏的运行器目录。 |
| Redline 窗口卡在屏幕上，或按 Insert 导致游戏崩溃 | 替换旧版 Redline 文件，并改用暂停菜单入口进入。 |
| 手柄在 `VISE Plugins` 列表中无响应 | 在该列表中使用键盘方向键、Enter 和 Esc；进入 Redline 套件菜单后可使用十字键或左摇杆。 |
| 设置没有保存 | 修改设置后请恢复游戏（退出暂停菜单）。 |
| 没有回火或火焰 | 请安装**顶级排气**（改装列表中的最后一项）。**大型排气火焰**还需要引擎升级达到 2 级或以上。 |
| 没有降档补油轰油 | 该功能现默认关闭。请在菜单中开启**降档补油轰油**。 |
| 声音重复或杂乱 | 检查是否存在重复安装。若同时安装了其他排气模组，请尝试将**排气兼容模式**设为**共享**。LMB 环境下的声音失真仍在排查中。 |
| 加载的仍是旧版本 | 查看 `vise.log` 第一行确认当前生效的运行器目录，并替换其中的两个 Redline 文件夹（`scripts` 与 `plugins`）。 |

### 反馈 Bug

如果引擎声浪听起来失真，请对比同一辆车在关闭与开启**引擎运转声浪**时的表现。分享日志前请隐藏个人路径信息。在 [Discord](https://discord.gg/Pkmt8JjHfd) 发帖时，请附上你的运行器名称与版本、VISE 版本、车型与改装件，以及 `vise.log`。**请务必在下次启动游戏前复制保存 `vise.log`**，因为每次启动都会覆盖该文件。如果是音频问题，附带一段简短视频会非常有帮助。

### 注意事项

- 1.0.9 在 VIctory Bogdy 3.2.0 Deluxe + VISE 1.2.0 上经过测试；其他运行器暂未在该版本下完整测试。
- **请先备份。** 保留一份旧版 Redline 文件的副本以便随时回滚。
- **已知问题：** 当 Phoenix 安装侧排气管时，大型排气火焰仍可能从车尾喷出。

## 常见问答

**为什么完全没有回火？** 请安装该车型在改装店排气列表中的最后一项（顶级排气）。更低等级的排气不会触发回火。

**我的车原厂就带涡轮，为什么听不到涡轮声？** 请安装涡轮改装件，或者打开 `plugins\Spool.ini` 并设置 `FactoryCars = 1`。

**我只想要其中一部分功能。** 在菜单中关闭不需要的开关即可。

**会改变车辆速度或操控手感吗？** 不会，本模组仅包含声浪与排气视觉效果。

**会掉帧吗？** 模组已尽量轻量化设计，但并非零开销。当帧率下降时，火焰尺寸会自动缩减以减轻负载。

**如何卸载？** 关闭游戏后，删除以下文件与文件夹：
- `scripts\Redline.luau`、`scripts\EngineTone.luau`、`scripts\Overrun.luau`
- `scripts\EngineToneAudio` 与 `scripts\OverrunAudio`
- `plugins\EngineToneMotion.asi`、`plugins\Spool.asi`、`plugins\Spool.ini`

## 加入 Discord

**https://discord.gg/Pkmt8JjHfd**

获取帮助、反馈 Bug、提交车型需求，并关注 Redline 及作者其他模组的最新进展。

## 音频素材鸣谢

以下 12 款车型背后的录音版权归各自原作者所有，不属于 Redline，经授权用于本模组，由 Redline 进行剪辑、混音与面向 GTA VI 的适配调校：

- **OFLU**（GK Spec R34 音源库）：Annis Elegy
- **RevoluSound Team（RST）**（FH6 声浪包）：Gauntlet Hellfire、Tailgater S、Tempesta、Itali RSX 与 Dubsta，以及 Sugoi 与 Dominator GT 的部分频段
- **Sash**（FH6 声浪包）：Gauntlet Hellfire 第二套排气，以及 APOC 与 Dubsta 的部分频段
- **No Hesi**：Vitello、Comet S2、APOC、Sugoi 与 Dominator GT，以及 Vigero ZX 的辅助层
- **Camaro 声浪包作者**（Dark Horse 与 GM）：Vigero ZX

如需原始音源请直接联系对应原作者；Redline 的许可协议不涵盖上述录音。

## 致谢与许可

**作者：ywsav (Aries)。** 版权所有 (c) 2026，保留所有权利。允许免费游玩，也允许在注明出处的前提下用于视频展示。未经许可，请勿重新上传、复用其文件或发布修改版本。详见 [LICENSE](LICENSE)。

制作过程中借助了 AI 工具（包括大多数车型的基础引擎声浪）。`SHA256SUMS.txt` 列出了官方压缩包内每个文件的哈希指纹；如果未改动的文件校验不一致，请重新下载一份干净副本。

本模组与 Rockstar Games 或 Take-Two Interactive 无任何关联，不包含任何游戏原始文件。

<!-- portwatch-verify-5r1iatarbh3b -->
