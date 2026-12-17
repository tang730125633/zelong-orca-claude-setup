# Claude Warm Paper for Orca — macOS 一键暖纸风主题 & 字体方案

![Claude Warm Paper for Orca 配色与字体预览](./preview.png)

一套为 **macOS 版 Orca** 整理的「Claude 暖纸风」完整视觉方案：把**原生主题插件**、**中英文开源衬线字体**、**终端配色**与**精确参数预设**打包进同一个干净仓库。

仓库根目录本身即是一个合法的 Orca 原生主题插件（`manifestVersion: 2`，`execution: "data"`，纯数据零代码、零权限风险），直接支持 `orca plugin install`。

## 里面包含什么？

1. **Orca 暖纸风主题插件（`zelong.claude-warm-paper` v1.1.0）**
   - 界面主题：**Claude Warm Paper**（日间象牙暖纸浅色）、**Claude Warm Charcoal**（夜间深暖炭色）
   - 终端配色：**Claude Warm Paper**、**Claude Warm Charcoal**、**Ghostty Matcha**（可选柔和抹茶护眼绿）
2. **中英文开源衬线阅读字体（`fonts/`，SIL OFL 1.1）**
   - `SourceSerif4-Variable.ttf` / `SourceSerif4-Italic-Variable.ttf`（英文衬线，Adobe Source Serif 4）
   - `NotoSerifSC-Variable.ttf`（中文衬线，思源宋体 / Noto Serif SC）
3. **预设参数与 Ghostty 同款配置（`presets/`）**
   - `presets/orca-appearance-preset.json`：完整精确参数备份
   - `presets/ghostty.config`：同款 `Monaco 14 + 抹茶护眼配色` 的 Ghostty 终端配置
4. **macOS 一键安全部署脚本（`install.sh`）**
   - 自动复制字体到 `~/Library/Fonts/`（幂等，已有同名同大小字体自动跳过）并温和刷新字体索引，不强杀任何 App；
   - 自动校验并安装 Orca 主题插件；
   - **绝不直接修改 Orca 本地 SQLite 数据库**，100% 安全零损坏，装完会在终端列出 5 项界面设置照抄即可。

---

## 方式 A：30 秒一键终端部署（推荐）

打开 macOS **终端（Terminal）**，直接复制粘贴以下两行回车即可：

```bash
git clone https://github.com/tang730125633/zelong-orca-claude-setup.git ~/zelong-orca-claude-setup
bash ~/zelong-orca-claude-setup/install.sh
```

> 💡 想先看一遍脚本会做什么再正式安装？可以先运行只读演练模式：
> ```bash
> bash ~/zelong-orca-claude-setup/install.sh --dry-run
> ```

---

## 方式 B：懒人 AI 一键部署提示词

不想自己敲终端命令？直接把下面这段话复制发给 **Orca 里的 AI**，它会自动帮你拉取仓库、装字体、装主题插件并一步步提示切换：

```text
请帮我部署这套 macOS Orca 暖纸风主题和字体方案：
https://github.com/tang730125633/zelong-orca-claude-setup

请按仓库里的 install.sh 和 README.md 执行：
1. 把仓库克隆到我本机目录（如 ~/zelong-orca-claude-setup）；
2. 运行 bash install.sh，把 fonts/ 里的 Source Serif 4 和 Noto Serif SC 安装到 ~/Library/Fonts/，并用 orca plugin validate 和 orca plugin install 安装这个暖纸风主题插件；
3. 不要直接修改我的 Orca SQLite 数据库，完成后把我在 Orca Settings 里需要切换的 5 项设置整理成简明清单发给我照着点就行。
```

---

## Orca Settings 照抄对照表

运行完 `install.sh` 后，打开 **Orca → Settings（`⌘,`）**，按下面对照表选完即可立刻生效（完整 JSON 备份见 [presets/orca-appearance-preset.json](./presets/orca-appearance-preset.json)）：

| 分类 | 设置项 | 推荐值 | 说明 |
| :--- | :--- | :--- | :--- |
| **外观主题** | Theme Mode | `System` | 跟随 macOS 日夜自动切换 |
| **外观主题** | Light App Theme | `Claude Warm Paper` | 日间象牙暖纸浅色 |
| **外观主题** | Dark App Theme | `Claude Warm Charcoal` | 夜间护眼深暖炭色 |
| **应用与聊天字体** | App Font Family | `Source Serif 4, Noto Serif SC` | 注意英文逗号分隔 |
| **应用与聊天字体** | Native Chat Font Family | `Source Serif 4, Noto Serif SC` | 聊天正文温润衬线排版 |
| **应用与聊天字体** | Native Chat Font Size / Contrast | `24` / `150` | 清晰易读不费眼 |
| **终端字体与排版** | Terminal Font Family | `Monaco` | macOS 自带经典等宽字体 |
| **终端字体与排版** | Font Size / Weight / Bold | `14` / `500` / `700` | 字形利落、粗细层次分明 |
| **终端字体与排版** | Line Height / Padding X / Y | `1` / `10` / `10` | 留白舒服不拥挤 |
| **终端字体与排版** | Cursor / Ligatures / Inactive Opacity | `block`（闪烁开）/ `auto` / `0.9` | 非活跃分屏轻度降透明 |
| **终端配色（默认）** | Light / Dark Terminal Theme | `Claude Warm Paper` / `Claude Warm Charcoal` | 与界面暖纸风浑然一体 |
| **终端配色（可选抹茶）** | Terminal Theme | `Ghostty Matcha` | 喜欢护眼抹茶绿可直接选此项 |
| **Claude Code 联动** | Claude Code Theme Sync | `true`（开启） | 自动同步 Claude Code 主题 |

### 可选：抹茶终端手动覆写色值

如果你想保留暖纸主题的 ANSI 调色，仅把终端底色/前景/光标改成同款抹茶灰绿，可在 Orca 终端配色覆写（`terminalColorOverrides`）中填入：

```json
{
  "background": "#28352E",
  "foreground": "#D3DDD5",
  "cursor": "#A8C5A2",
  "selectionBackground": "#46594D",
  "selectionForeground": "#E4EBE5"
}
```

---

## 可选：同步同款 Ghostty 抹茶终端配置

如果你本机也在用 [Ghostty](https://ghostty.org/)，可以执行下面命令同步同款 `Monaco 14 + 抹茶灰绿` 配置（会自动先备份原有配置，不会丢）：

```bash
mkdir -p ~/.config/ghostty
[ -f ~/.config/ghostty/config ] && cp ~/.config/ghostty/config ~/.config/ghostty/config.bak.$(date +%Y%m%d%H%M%S)
cp ~/zelong-orca-claude-setup/presets/ghostty.config ~/.config/ghostty/config
```

---

## 单独安装或校验插件（进阶）

如果你只需要 Orca 主题插件本体（无需字体与脚本），可直接通过 Orca CLI 从 GitHub 安装：

```bash
orca plugin install https://github.com/tang730125633/zelong-orca-claude-setup
```

本地静态校验命令：

```bash
orca plugin validate ~/zelong-orca-claude-setup
```

---

## 仓库目录结构

```text
zelong-orca-claude-setup/
├── orca-plugin.json                  # Orca 原生插件清单 (manifestVersion 2, data-only)
├── themes/
│   ├── claude-warm-paper.json        # 日间象牙暖纸界面主题
│   └── claude-warm-charcoal.json     # 夜间深暖炭界面主题
├── terminal/
│   ├── claude-warm-paper.json        # 暖纸浅色 16 色终端主题
│   ├── claude-warm-charcoal.json     # 暖炭深色 16 色终端主题
│   └── ghostty-matcha.json           # 抹茶护眼 16 色终端主题
├── fonts/
│   ├── SourceSerif4-Variable.ttf     # Source Serif 4 (SIL OFL 1.1)
│   ├── SourceSerif4-Italic-Variable.ttf
│   ├── NotoSerifSC-Variable.ttf      # Noto Serif SC (SIL OFL 1.1)
│   ├── OFL-Source-Serif-4.txt        # Source Serif 4 开源许可
│   └── OFL-Noto-Serif-SC.txt         # Noto Serif SC 开源许可
├── presets/
│   ├── orca-appearance-preset.json   # Orca 视觉与终端精确参数预设
│   └── ghostty.config                # 同款 Ghostty 终端配置
├── preview.png                       # 主题配色与字体效果预览图
├── install.sh                        # macOS 一键部署脚本（支持 --dry-run）
├── LICENSE                           # MIT 开源协议（含字体许可说明）
└── README.md                         # 本说明文档
```

## 开源许可说明

- **Orca 主题插件、配置预设与部署脚本**：采用 [MIT License](./LICENSE) 开源许可。
- **随仓库附带的字体文件（`fonts/` 目录）**：均采用 **SIL Open Font License 1.1（SIL OFL 1.1）** 合法开源分发：
  - **Source Serif 4**：Copyright 2014–2021 Adobe Systems Incorporated，详见 [fonts/OFL-Source-Serif-4.txt](./fonts/OFL-Source-Serif-4.txt)
  - **Noto Serif SC**：Copyright 2017–2024 Adobe，详见 [fonts/OFL-Noto-Serif-SC.txt](./fonts/OFL-Noto-Serif-SC.txt)
