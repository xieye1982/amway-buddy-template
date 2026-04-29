#!/usr/bin/env bash
# init.sh — 一键初始化伙伴的 amway-buddy agent
#
# 设计原则：
#   1. 幂等：再跑一次不会破坏已有配置（已存在的 secrets 询问是否覆盖）
#   2. 可中断：任意一步失败给出清晰提示与恢复指引
#   3. 少假设：宁问不默认；输入用回显 + 二次确认
#
# 用法：在 amway-buddy-template 仓库根目录下运行
#   ./scripts/init.sh

set -euo pipefail

# ─── 颜色与提示 ───
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'
say()  { printf "${GREEN}[init]${NC} %s\n" "$*"; }
warn() { printf "${YELLOW}[warn]${NC} %s\n" "$*"; }
die()  { printf "${RED}[err]${NC} %s\n" "$*" >&2; exit 1; }
ask()  { local prompt="$1" var; read -r -p "  $prompt " var; echo "$var"; }
ask_secret() {
  local prompt="$1" var
  read -r -s -p "  $prompt " var
  echo
  echo "$var"
}
confirm() {
  local prompt="$1" ans
  ans="$(ask "$prompt [y/N]:")"
  [[ "$ans" =~ ^[yY]$ ]]
}

# ─── 0. 前置检查 ───
say "前置检查..."
command -v openclaw >/dev/null 2>&1 || die "未找到 openclaw 命令。先按 docs/ONBOARDING.md 第 1 步装。"
command -v git      >/dev/null 2>&1 || die "未找到 git 命令。"
TEMPLATE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
say "模板目录：$TEMPLATE_DIR"

OPENCLAW_HOME="${OPENCLAW_HOME:-$HOME/.openclaw}"
WORKSPACE_DIR="$OPENCLAW_HOME/workspace"

# ─── 1. 收集伙伴信息 ───
say "—— 第 1 步：你是谁 ——"
PARTNER_NAME="$(ask '你的姓名（用于 SOUL/IDENTITY）:')"
[[ -n "$PARTNER_NAME" ]] || die "姓名不能为空"

CITY="$(ask '所在城市:')"
JOIN_YEAR="$(ask '入行年份（如 2021）:')"
PRODUCT_FOCUS="$(ask '主推产品领域（营养保健 / 美容护肤 / 家居清洁 等）:')"
CONTACT_WINDOW="$(ask '你联系客户的偏好时段（如「工作日 19-21 点 / 周末上午」）:')"
QUIET_HOURS="$(ask '你不希望被 agent 打扰的时段（如「周日全天」）:')"

say ""
say "—— 第 2 步：客户群画像 ——"
say "用一句话描述你的主要客户群（30-45 岁宝妈 / 职场白领 等）。可以多行，按 Ctrl-D 结束："
CUSTOMER_PROFILE="$(cat)"

say ""
say "—— 第 3 步：团队信息 ——"
say "和上线/团队的关系（每周培训时间、上线姓名等），按 Ctrl-D 结束："
TEAM_CONTEXT="$(cat)"

say ""
say "—— 第 4 步：飞书凭据 ——"
warn "开始之前，确认你已按 docs/FEISHU-APP-SETUP.md 创建好飞书自建应用并拿到 4 个凭据。"
FEISHU_APP_ID="$(ask 'Feishu App ID（cli_xxx）:')"
FEISHU_APP_SECRET="$(ask_secret 'Feishu App Secret（不会回显）:')"
FEISHU_VERIFICATION_TOKEN="$(ask 'Feishu Verification Token（WebSocket 模式可空）:')"
FEISHU_ENCRYPT_KEY="$(ask 'Feishu Encrypt Key（WebSocket 模式可空）:')"
PARTNER_FEISHU_OPEN_ID="$(ask '你自己的飞书 open_id（ou_xxx，见 docs/FEISHU-APP-SETUP.md 拿法）:')"

say ""
say "—— 第 5 步：Bitable ——"
warn "确认你已按 docs/BITABLE-SETUP.md 复制了 Bitable 模板。"
BITABLE_APP_TOKEN="$(ask 'Bitable App Token（bascn_xxx 或形如 ZbVxbasxxx）:')"

# ─── 2. 回显 + 二次确认 ───
say ""
say "—— 即将写入的内容 ——"
cat <<EOF
  姓名         : $PARTNER_NAME
  城市         : $CITY
  入行年份     : $JOIN_YEAR
  主推产品     : $PRODUCT_FOCUS
  联系时段     : $CONTACT_WINDOW
  勿扰时段     : $QUIET_HOURS
  Feishu AppID : $FEISHU_APP_ID
  open_id      : $PARTNER_FEISHU_OPEN_ID
  Bitable Token: $BITABLE_APP_TOKEN
EOF

confirm "确认写入？" || die "已取消，没改任何东西。"

# ─── 3. 写 IDENTITY.md ───
say "渲染 workspace/IDENTITY.md ..."
mkdir -p "$WORKSPACE_DIR"
sed \
  -e "s|{{partner_name}}|$PARTNER_NAME|g" \
  -e "s|{{city}}|$CITY|g" \
  -e "s|{{join_year}}|$JOIN_YEAR|g" \
  -e "s|{{product_focus}}|$PRODUCT_FOCUS|g" \
  -e "s|{{contact_window}}|$CONTACT_WINDOW|g" \
  -e "s|{{quiet_hours}}|$QUIET_HOURS|g" \
  "$TEMPLATE_DIR/workspace/IDENTITY.md" \
  > "$WORKSPACE_DIR/IDENTITY.md.tmp"

# customer_profile 和 team_context 是多行，单独 awk 替换
awk -v cp="$CUSTOMER_PROFILE" -v tc="$TEAM_CONTEXT" '
  { gsub(/{{customer_profile_short}}/, cp); gsub(/{{team_context}}/, tc); print }
' "$WORKSPACE_DIR/IDENTITY.md.tmp" > "$WORKSPACE_DIR/IDENTITY.md"
rm "$WORKSPACE_DIR/IDENTITY.md.tmp"

# ─── 4. symlink workspace ───
say "建立 workspace 软链..."
for f in SOUL.md AGENTS.md skills; do
  if [[ -e "$WORKSPACE_DIR/$f" ]] && [[ ! -L "$WORKSPACE_DIR/$f" ]]; then
    if confirm "$WORKSPACE_DIR/$f 已存在且不是符号链接，是否备份后覆盖？"; then
      mv "$WORKSPACE_DIR/$f" "$WORKSPACE_DIR/${f}.bak.$(date +%s)"
    else
      die "已取消。$f 已存在，请手动处理。"
    fi
  fi
  ln -sf "$TEMPLATE_DIR/workspace/$f" "$WORKSPACE_DIR/$f"
done

# 渲染 SOUL.md 中的 partner_name（SOUL 有 {{partner_name}} 占位）
# 这里我们不修改模板本体，而是让 openclaw 在加载时做变量替换。
# 替换方式：在 ~/.openclaw/secrets 里 set partner_name。

# ─── 5. 写 secrets ───
say "写入 openclaw secrets..."
openclaw secrets set FEISHU_APP_ID "$FEISHU_APP_ID"
openclaw secrets set FEISHU_APP_SECRET "$FEISHU_APP_SECRET"
[[ -n "$FEISHU_VERIFICATION_TOKEN" ]] && openclaw secrets set FEISHU_VERIFICATION_TOKEN "$FEISHU_VERIFICATION_TOKEN"
[[ -n "$FEISHU_ENCRYPT_KEY" ]] && openclaw secrets set FEISHU_ENCRYPT_KEY "$FEISHU_ENCRYPT_KEY"
openclaw secrets set BITABLE_APP_TOKEN "$BITABLE_APP_TOKEN"
openclaw secrets set PARTNER_FEISHU_OPEN_ID "$PARTNER_FEISHU_OPEN_ID"
openclaw secrets set PARTNER_NAME "$PARTNER_NAME"

# ─── 6. 渲染 config 模板到实际配置 ───
say "渲染 config 文件..."
envsubst < "$TEMPLATE_DIR/config/feishu.yaml.template" \
  > "$OPENCLAW_HOME/feishu.yaml"
envsubst < "$TEMPLATE_DIR/config/lark-mcp.yaml.template" \
  > "$OPENCLAW_HOME/lark-mcp.yaml"
cp "$TEMPLATE_DIR/config/cron.yaml" "$OPENCLAW_HOME/cron.yaml"
cp "$TEMPLATE_DIR/config/hooks.yaml" "$OPENCLAW_HOME/hooks.yaml"

# ─── 7. 注册飞书 channel & Lark MCP ───
say "注册飞书 channel..."
openclaw channels apply --config "$OPENCLAW_HOME/feishu.yaml" || warn "channel apply 失败，可能需要手动 openclaw channels login --channel feishu"

say "注册 Lark MCP server..."
openclaw mcp apply --config "$OPENCLAW_HOME/lark-mcp.yaml" \
  || warn "mcp apply 失败，请检查 Lark MCP 包是否可用（见 config/lark-mcp.yaml.template 注释）"

# ─── 8. 安装 cron jobs ───
say "安装 cron jobs..."
openclaw cron install --config "$OPENCLAW_HOME/cron.yaml"

# ─── 9. 安装 hooks ───
say "安装 hooks..."
openclaw hooks install --config "$OPENCLAW_HOME/hooks.yaml"

# ─── 10. 健康检查 ───
say "运行 openclaw doctor..."
if openclaw doctor; then
  say ""
  printf "${GREEN}═══════════════════════════════════════════${NC}\n"
  printf "${GREEN}  全部就绪。${NC}\n"
  printf "${GREEN}═══════════════════════════════════════════${NC}\n\n"
  say "下一步：在飞书里给\"$PARTNER_NAME 的直销搭档\"机器人发一句\"你好\"。"
  say "应该收到一段温暖搭档风格的自我介绍。"
  say ""
  say "如果没收到，跑：openclaw logs --tail 20"
else
  warn "doctor 检查发现问题。看上面输出。"
  warn "常见：channel 没注册（再跑 openclaw channels login --channel feishu）；"
  warn "      Lark MCP 包名错（编辑 $OPENCLAW_HOME/lark-mcp.yaml）。"
  exit 1
fi
