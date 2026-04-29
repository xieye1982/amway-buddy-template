#!/usr/bin/env bash
# healthcheck.sh — 跑一遍核心组件检查
#
# 用法：./scripts/healthcheck.sh
# 用途：部署后或感觉"agent 怪怪的"时跑，给一份诊断报告

set -uo pipefail   # 不用 -e，让所有检查都跑完再总结

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok()   { printf "${GREEN}✓${NC} %s\n" "$*"; }
fail() { printf "${RED}✗${NC} %s\n" "$*"; FAILED=$((FAILED+1)); }
warn() { printf "${YELLOW}!${NC} %s\n" "$*"; }
FAILED=0

echo "════ 健康检查 ════"

# 1) openclaw 可用
if command -v openclaw >/dev/null 2>&1; then
  ok "openclaw CLI 已安装（$(openclaw --version 2>/dev/null || echo 未知版本))"
else
  fail "未找到 openclaw CLI"
fi

# 2) gateway 在跑
if openclaw status 2>/dev/null | grep -qi "running"; then
  ok "gateway 在跑"
else
  fail "gateway 未运行（试 openclaw start）"
fi

# 3) 关键 secrets 都有
for secret in FEISHU_APP_ID FEISHU_APP_SECRET BITABLE_APP_TOKEN PARTNER_FEISHU_OPEN_ID PARTNER_NAME; do
  if openclaw secrets get "$secret" >/dev/null 2>&1; then
    ok "secret $secret 已设置"
  else
    fail "secret $secret 缺失（跑 openclaw secrets set $secret xxx）"
  fi
done

# 4) workspace 文件都在
WORKSPACE_DIR="${OPENCLAW_HOME:-$HOME/.openclaw}/workspace"
for f in SOUL.md AGENTS.md IDENTITY.md; do
  if [[ -e "$WORKSPACE_DIR/$f" ]]; then
    ok "workspace/$f 存在"
  else
    fail "workspace/$f 缺失"
  fi
done

# 5) 7 个 skills 都在
for skill in daily-coach-pulse followup-priority followup-design prospect-intake followup-record weekly-review talk-track-draft; do
  if [[ -e "$WORKSPACE_DIR/skills/$skill/SKILL.md" ]]; then
    ok "skill $skill 已加载"
  else
    fail "skill $skill 缺失"
  fi
done

# 6) cron 已注册
if openclaw cron list 2>/dev/null | grep -q "daily_coach_pulse"; then
  ok "cron daily_coach_pulse 已注册"
else
  fail "cron daily_coach_pulse 未注册"
fi

# 7) Lark MCP 在跑
if openclaw mcp list 2>/dev/null | grep -q "lark"; then
  ok "Lark MCP server 已注册"
else
  fail "Lark MCP server 未注册"
fi

# 8) 飞书 channel 已注册
if openclaw channels list 2>/dev/null | grep -qi "feishu"; then
  ok "feishu channel 已注册"
else
  fail "feishu channel 未注册"
fi

echo ""
if [[ $FAILED -eq 0 ]]; then
  printf "${GREEN}全部检查通过。${NC}\n"
  exit 0
else
  printf "${RED}有 $FAILED 项失败。${NC}\n"
  exit 1
fi
