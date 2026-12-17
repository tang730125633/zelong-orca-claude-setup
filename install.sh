#!/usr/bin/env bash
set -euo pipefail

# Claude Warm Paper for Orca — macOS 一键部署脚本
# 幂等、只增不破坏原配置，不直接修改 Orca SQLite 数据库。

DRY_RUN=false

usage() {
  cat <<'EOF'
用法:
  bash install.sh            # 安装开源衬线字体 + 校验并安装 Orca 暖纸风主题插件
  bash install.sh --dry-run  # 仅演练与校验，不写入任何本机文件或插件目录
  bash install.sh --help     # 显示本帮助
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run)
      DRY_RUN=true
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "❌ 未知参数: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FONTS_SRC="$REPO_DIR/fonts"
FONTS_DEST="$HOME/Library/Fonts"

echo "============================================================"
echo "  Claude Warm Paper for Orca — macOS 主题与字体部署"
if $DRY_RUN; then
  echo "  [DRY-RUN 模式：仅预览将执行的操作，不做任何写入]"
fi
echo "============================================================"
echo ""

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "⚠️  检测到当前系统并非 macOS ($(uname -s))，字体目录 ~/Library/Fonts 仅适用于 macOS。"
  echo "   你仍可手动安装 fonts/ 下的 .ttf 字体，并用 orca plugin install 安装主题插件。"
  echo ""
fi

# ------------------------------------------------------------
# Step 1: 安装开源衬线字体到 ~/Library/Fonts/
# ------------------------------------------------------------
echo "[Step 1/3] 安装开源衬线字体 (Source Serif 4 + Noto Serif SC)"

if [[ ! -d "$FONTS_SRC" ]]; then
  echo "❌ 未找到字体目录: $FONTS_SRC" >&2
  exit 1
fi

if $DRY_RUN; then
  if [[ ! -d "$FONTS_DEST" ]]; then
    echo "  [dry-run] 将创建目录: $FONTS_DEST"
  fi
else
  mkdir -p "$FONTS_DEST"
fi

INSTALLED_COUNT=0
SKIPPED_COUNT=0

file_size_bytes() {
  local target="$1"
  if stat -f%z "$target" >/dev/null 2>&1; then
    stat -f%z "$target"
  else
    wc -c < "$target" | tr -d ' '
  fi
}

shopt -s nullglob
FONT_FILES=("$FONTS_SRC"/*.ttf)
shopt -u nullglob

if [[ ${#FONT_FILES[@]} -eq 0 ]]; then
  echo "❌ $FONTS_SRC 中未找到 .ttf 字体文件" >&2
  exit 1
fi

for src in "${FONT_FILES[@]}"; do
  base="$(basename "$src")"
  dest="$FONTS_DEST/$base"
  src_size="$(file_size_bytes "$src")"

  if [[ -f "$dest" ]]; then
    dest_size="$(file_size_bytes "$dest")"
    if [[ "$src_size" == "$dest_size" ]]; then
      echo "  ✓ 已存在同大小字体，跳过: $base"
      SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
      continue
    fi
  fi

  if $DRY_RUN; then
    echo "  [dry-run] 将复制: $base -> $dest"
  else
    cp "$src" "$dest"
    echo "  + 已安装字体: $base -> $dest"
  fi
  INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
done

if $DRY_RUN; then
  echo "  [dry-run] 字体安装完成后将温和刷新 macOS 字体索引（不强杀任何 App）"
else
  if [[ "$INSTALLED_COUNT" -gt 0 ]]; then
    # macOS fontd 会自动监听 ~/Library/Fonts；顺手刷新 Spotlight/字体索引，不强杀任何应用
    if command -v mdimport >/dev/null 2>&1; then
      mdimport "$FONTS_DEST" >/dev/null 2>&1 || true
    fi
    if command -v fc-cache >/dev/null 2>&1; then
      fc-cache -f "$FONTS_DEST" >/dev/null 2>&1 || true
    fi
    echo "  ✓ 已刷新字体注册（未重启任何正在运行的应用；如 Orca 已打开，切换字体时重开设置页即可生效）"
  else
    echo "  ✓ 所有字体均已就绪（共跳过 $SKIPPED_COUNT 个）"
  fi
fi
echo ""

# ------------------------------------------------------------
# Step 2: 校验并安装 Orca 暖纸风主题插件
# ------------------------------------------------------------
echo "[Step 2/3] 校验并安装 Orca 原生主题插件 (zelong.claude-warm-paper)"

ORCA_BIN=""
if command -v orca >/dev/null 2>&1; then
  ORCA_BIN="$(command -v orca)"
elif [[ -x "/Applications/Orca.app/Contents/Resources/bin/orca" ]]; then
  ORCA_BIN="/Applications/Orca.app/Contents/Resources/bin/orca"
fi

if [[ -n "$ORCA_BIN" ]]; then
  echo "  ✓ 检测到 Orca CLI: $ORCA_BIN"
  echo "  → 运行静态校验: orca plugin validate"
  "$ORCA_BIN" plugin validate "$REPO_DIR"
  if $DRY_RUN; then
    echo "  [dry-run] 将运行: $ORCA_BIN plugin install \"$REPO_DIR\""
  else
    echo "  → 安装插件到本地 Orca..."
    "$ORCA_BIN" plugin install "$REPO_DIR"
    echo "  ✓ 插件安装完成！"
  fi
else
  echo "  ⚠️  未在 PATH 或 /Applications/Orca.app 中检测到 orca CLI。"
  echo "     请通过以下任一方式手动安装主题插件："
  echo "     1) 打开 Orca → Settings → Plugins → Install from folder，选择本仓库文件夹："
  echo "        $REPO_DIR"
  echo "     2) 或在 Orca 设置中启用 CLI 后运行："
  echo "        orca plugin install \"$REPO_DIR\""
fi
echo ""

# ------------------------------------------------------------
# Step 3: 打印 Orca Settings 照抄清单与可选 Ghostty 同步命令
# ------------------------------------------------------------
echo "[Step 3/3] 接下来在 Orca Settings 里直接照抄这 5 项设置"
echo "------------------------------------------------------------"
echo "说明：本脚本不会直接改写 Orca 的 SQLite 数据库，保证 100% 安全零损坏。"
echo "请在 Orca 界面打开 Settings（⌘,）按下方对照设置即可："
echo ""
echo "1. 外观主题（Appearance → Theme）"
echo "   - 主题模式：System（跟随系统日夜自动切换）"
echo "   - 日间浅色主题：Claude Warm Paper"
echo "   - 夜间深色主题：Claude Warm Charcoal"
echo ""
echo "2. 应用与原生聊天字体（Appearance → Font / Native Chat）"
echo "   - App Font Family：Source Serif 4, Noto Serif SC"
echo "   - Native Chat Font Family：Source Serif 4, Noto Serif SC"
echo "   - Native Chat Font Size：24   |   Contrast：150"
echo ""
echo "3. 终端字体与排版（Terminal）"
echo "   - Font Family：Monaco   |   Font Size：14"
echo "   - Font Weight：500      |   Bold Weight：700"
echo "   - Line Height：1        |   Padding X / Y：10 / 10"
echo "   - Cursor：Block（开启闪烁）| Ligatures：auto | Inactive Opacity：0.9"
echo ""
echo "4. 终端配色（Terminal → Theme）"
echo "   - 默认跟随暖纸风：Light 选 Claude Warm Paper，Dark 选 Claude Warm Charcoal"
echo "   - 可选抹茶护眼终端：直接选插件自带的 Ghostty Matcha"
echo "     （或手动覆写配色：bg #28352E / fg #D3DDD5 / cursor #A8C5A2 / selBg #46594D / selFg #E4EBE5）"
echo ""
echo "5. Claude Code 自动同步主题"
echo "   - 开启 Claude Code Theme Sync（true）"
echo ""
echo "------------------------------------------------------------"
echo "可选：如果你也使用 Ghostty 终端，可运行以下命令同步同款 Monaco 14 + 抹茶配色"
echo "（会先自动备份原有配置，不会覆盖丢失）："
echo ""
echo "  mkdir -p ~/.config/ghostty"
echo "  [ -f ~/.config/ghostty/config ] && cp ~/.config/ghostty/config ~/.config/ghostty/config.bak.\$(date +%Y%m%d%H%M%S)"
echo "  cp \"$REPO_DIR/presets/ghostty.config\" ~/.config/ghostty/config"
echo ""
echo "完整参数备份见：$REPO_DIR/presets/orca-appearance-preset.json"
echo "============================================================"
echo "✅ 部署流程结束！"
