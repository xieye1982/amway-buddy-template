#!/usr/bin/env bash
# verify-im-target.sh — pre_tool_use hook（matcher: mcp__lark__im_send_message）
#
# 拦截发给非 partner 自己的飞书消息工具调用。
# 退出码：0 = 放行；非零 = 拦截（block_on_failure: true）。
#
# ⚠ 执行阶段任务：openclaw pre_tool_use hook 把工具调用参数传给本脚本的具体方式
#   需对照 https://docs.openclaw.ai/tools/exec-approvals.md 实测。

set -euo pipefail

PARTNER_ID="${PARTNER_FEISHU_OPEN_ID:-}"
[[ -n "$PARTNER_ID" ]] || { echo "PARTNER_FEISHU_OPEN_ID 未设置" >&2; exit 1; }

# 工具调用参数通常以 JSON 从 stdin 传入
# 期望结构（猜测）：{"tool": "mcp__lark__im_send_message", "args": {"receive_id": "ou_xxx", ...}}
if ! command -v jq >/dev/null 2>&1; then
  echo "verify-im-target: 需要 jq 才能解析工具参数" >&2
  exit 1
fi

PAYLOAD="$(cat)"
RECEIVE_ID="$(echo "$PAYLOAD" | jq -r '.args.receive_id // .arguments.receive_id // .params.receive_id // empty')"

if [[ -z "$RECEIVE_ID" ]]; then
  # 解析失败，保守拦截（避免误发）
  echo "verify-im-target: 解析不出 receive_id，拦截" >&2
  echo "原始 payload：" >&2
  echo "$PAYLOAD" >&2
  exit 1
fi

if [[ "$RECEIVE_ID" == "$PARTNER_ID" ]]; then
  exit 0
fi

echo "verify-im-target: 拒绝发送到 $RECEIVE_ID（仅允许发给 $PARTNER_ID 自己）" >&2
exit 1
