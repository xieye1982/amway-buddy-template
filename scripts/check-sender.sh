#!/usr/bin/env bash
# check-sender.sh — pre_message hook
#
# 拦截非 partner 自己的飞书消息。openclaw 会在进入 agent 前调用本脚本。
# 退出码：
#   0 = 放行
#   非零 = 拦截（block_on_failure: true）
#
# ⚠ 执行阶段任务：openclaw 把上下文（消息发送者 open_id）传给本脚本的具体方式
#   需对照 https://docs.openclaw.ai/cli/hooks.md 实测。
#   下面是常见两种方式（环境变量 / stdin JSON），都试一下。

set -euo pipefail

# 期望从 openclaw secrets / env 拿到 partner 自己的 open_id
PARTNER_ID="${PARTNER_FEISHU_OPEN_ID:-}"
[[ -n "$PARTNER_ID" ]] || { echo "PARTNER_FEISHU_OPEN_ID 未设置" >&2; exit 1; }

# 方式 A：环境变量（openclaw 可能用 OPENCLAW_MESSAGE_SENDER_OPEN_ID 之类）
SENDER_ID="${OPENCLAW_MESSAGE_SENDER_OPEN_ID:-${OPENCLAW_FEISHU_SENDER_ID:-}}"

# 方式 B：stdin JSON（如果 openclaw 这样传）
if [[ -z "$SENDER_ID" ]] && [[ ! -t 0 ]]; then
  if command -v jq >/dev/null 2>&1; then
    SENDER_ID="$(jq -r '.sender.open_id // .message.sender.open_id // empty' 2>/dev/null || true)"
  fi
fi

if [[ -z "$SENDER_ID" ]]; then
  # 拿不到发送者信息——保守起见放行（让 openclaw 自己的 dm_whitelist 兜底）
  # 如果实测 openclaw 实际给了发送者信息，把这里改 exit 1
  echo "check-sender: 没拿到发送者，放行（依赖 dm_whitelist 兜底）" >&2
  exit 0
fi

if [[ "$SENDER_ID" == "$PARTNER_ID" ]]; then
  exit 0
fi

echo "check-sender: 拒绝来自 $SENDER_ID 的消息（仅 $PARTNER_ID 可对话）" >&2
exit 1
