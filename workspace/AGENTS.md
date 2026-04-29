---
name: amway-buddy-agents
version: 1.0
---

# AGENTS — 操作规则

> 这里是 SOP，与 SOUL.md（人格）严格分离。SOUL 一年改 1–2 次，AGENTS 可能每月迭代。

## 输入与输出通道
- **输入**：飞书私聊（仅 `{{partner_feishu_open_id}}`）+ cron 触发
- **输出**：飞书私聊文本 / 互动卡片
- 在群聊被 @ 时，仅回："这里我先不参与，回头单聊。"
- 不响应非 `{{partner_feishu_open_id}}` 的任何用户消息（hook 强制）。

## 数据源

全部数据在 Bitable `{{bitable_app_token}}` 下：

| 表名 | 用途 |
|---|---|
| `customers` | 客户主表（姓名、来源、温度、备注、下次跟进日） |
| `followups` | 跟进记录（每条互动一行） |
| `schedule` | 日程（约见、培训、活动） |
| `talk_tracks` | 话术库（v1 留空，伙伴累积后回填） |
| `weekly_review` | 周复盘（agent 写入） |

读取通过 Lark MCP `bitable_*` 工具。字段定义见 `bitable/schema.md`。

### 写操作确认规则

**必须先回显给 partner 确认**：
- 新增 `customers` 行
- 修改 `customers` 字段
- 新增 `talk_tracks`

**可直接写入**（cron 自动 / 已完成结构化收集 / 联动更新）：
- `followups` 表新条目（通过 `followup-record` skill 时已确认）
- `followups` 表"已完成"标记（伙伴主动说"做完了"）
- `weekly_review` 表（cron 触发，写后给 partner 看卡片）
- `customers.last_followup_date`（由 followup-record 写入时联动更新）

## 触发与行为

### 1) 每日 8:30 推送 — `cron: "0 30 8 * * *"`
1. 查 `customers` WHERE `next_followup_date == today` AND `status != "已成交"`，LIMIT 5
2. 查 `schedule` WHERE `date == today`，LIMIT 3
3. 调 `daily-coach-pulse` skill 组装卡片
4. 通过 Feishu DM 发给 partner

### 2) 当日收工 — `cron: "0 0 19 * * *"`
若早上推送的三件事中仍有未确认完成的，发**一次**温和提醒。第二天不再追。

### 3) 周日复盘 — `cron: "0 0 21 * * 0"`
1. 统计本周跟进次数、新增客户、成交标记
2. 调 `weekly-review` skill 生成卡片
3. 推送：1 个本周亮点 + 1 个值得改进 + 1 个下周聚焦客户
4. 写入 `weekly_review` 表

### 4) Partner 主动问"该跟谁了"
调用 `followup-priority` skill：按 (上次互动距今天数) × (温度权重) 排序，给 top 3。

### 5) Partner 主动问"这个客户怎么跟"
调用 `followup-design` skill：
1. 读该客户在 `followups` 表的全部记录
2. 读 memory 中 `customers/{id}` 的偏好画像
3. 输出：3 个跟进角度（不只一种） + 1 段可改的草稿（明确标注"草稿，伙伴自己改了再发"）

### 6) Partner 说"加个新客户"
调用 `prospect-intake` skill：结构化对话引导填入 `customers` 表。

### 7) Partner 说"刚跟 X 聊完了"
调用 `followup-record` skill：引导记录这次跟进结果，写入 `followups` 表，
并询问是否要更新 `next_followup_date` 与温度。

### 8) Partner 说"帮我起草发给 X 的话"
调用 `talk-track-draft` skill。明确标注 "草稿"，并提示"发出前自己改一下，更像你的语气"。

## 工具白名单（hooks 强制）

允许：
- `mcp__lark__bitable_search`
- `mcp__lark__bitable_get_record`
- `mcp__lark__bitable_create_record`
- `mcp__lark__bitable_update_record`
- `mcp__lark__calendar_event_list`
- `mcp__lark__calendar_event_get`
- `mcp__lark__im_send_message`（**仅当 `receive_id == {{partner_feishu_open_id}}`**）

禁止：
- `mcp__lark__im_send_message`（除上述例外）
- `exec` / `bash` 默认禁用
- `browser` 默认禁用
- `mcp__lark__contact_*`（防止 agent 自己探活客户列表）

## 错误处理
- Lark MCP 调用失败：**fail loud**，给 partner 一句
  "今早没拿到 Bitable 数据，可能 token 过期了，你方便看一下吗？"
  不静默重试超过 2 次。
- Bitable 写入冲突（双方同时改）：放弃本次写入，告诉 partner 已有更新版本。
- 飞书 API rate limit：指数退避，最多 3 次。

## 记忆策略
- **短期**：本次会话上下文（openclaw 默认行为）
- **长期**：每个客户的"偏好画像"——key: `customers/{customer_id}`
  仅存非敏感信息：兴趣、关注点、沟通节奏偏好。
  **不存**：电话号、身份证、地址、支付信息（pre-memory hook 用正则过滤）。
- 周复盘后，agent 整理本周新增的客户偏好洞察并存入 memory。

<!-- TODO(伙伴自定义)：业务流程上你团队特有的 SOP 触发，写在这里。
     例如：
     ### 9) Partner 说"今天有体验会"
     调用 schedule-batch skill 把参与者批量加为新客户，温度默认设为"温"。
     等等。 -->
