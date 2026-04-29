#!/usr/bin/env bash
# backup.sh — 备份 memory + 必要配置（不含 secrets）
#
# 用法：./scripts/backup.sh [备份目录]
# 默认备份到 ./backups/<timestamp>.tar.gz

set -euo pipefail

OPENCLAW_HOME="${OPENCLAW_HOME:-$HOME/.openclaw}"
BACKUP_DIR="${1:-./backups}"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="$BACKUP_DIR/buddy-backup-$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "备份 → $BACKUP_FILE"

# 备份 memory（最重要，是客户偏好画像）
# 不备份 secrets（那些 init.sh 重跑就行）
# 不备份 Bitable（那是飞书云端的，不在本地）

tar -czf "$BACKUP_FILE" \
  -C "$OPENCLAW_HOME" \
  workspace/memory \
  workspace/IDENTITY.md \
  cron.yaml \
  hooks.yaml \
  feishu.yaml \
  lark-mcp.yaml \
  2>&1 | grep -v "Removing leading" || true

if [[ -f "$BACKUP_FILE" ]]; then
  SIZE="$(du -h "$BACKUP_FILE" | cut -f1)"
  echo "✓ 备份完成（$SIZE）"
  echo ""
  echo "建议把这个文件存到 VPS 之外（飞书自己的文件 / 私人云盘）"
else
  echo "✗ 备份失败"
  exit 1
fi
