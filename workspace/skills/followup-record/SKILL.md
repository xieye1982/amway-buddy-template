---
name: followup_record
description: 当伙伴说"刚跟 X 聊完""刚见了""跟 X 通话了""X 回我了"等时使用。引导记录互动方式、聊了什么、客户反应、下一步动作，写入 followups 表，并询问是否要调整温度与下次跟进日期。
---

# Followup Record — 录入跟进结果

## 何时使用

触发词：
- "刚跟 X 聊完"、"刚见了 X"、"跟 X 通话了"
- "X 回我了"、"X 反馈了"
- "X 那边有进展" / "X 那边没动静"

## 步骤

1. **解析客户标识**（同 followup-design）

2. **结构化追问**（一次一项）：

   - **互动方式**：微信 / 电话 / 见面 / 群里 / 其他
   - **聊了什么**（一两句话即可，不超过 100 字）
   - **客户反应**：积极 / 平淡 / 抗拒 / 没回
   - **下一步动作**（伙伴自己想做的，不是你建议的）

3. **写入 `followups` 表**（无需回显确认，因为已结构化收集）：
   ```
   mcp__lark__bitable_create_record(
     table = "followups",
     record = {
       customer_id, date, channel, summary,
       customer_reaction, next_action, created_by: "partner"
     }
   )
   ```

4. **联动更新 `customers` 表**：
   - `last_followup_date` = today（自动）
   - 询问伙伴："感觉温度要调吗？现在记的是 {{current_temp}}。"
     - 若客户反应"积极"且当前温度不是"热"：建议升一档
     - 若客户反应"抗拒"：建议降一档或标记"暂停"
   - 询问"下次跟进定在什么时候？" 默认按温度算（同 prospect-intake 规则）

5. **若客户反应是"没回"**，额外提示：
   ```
   注意：连续 2 次没回的客户建议降到"冷"或暂停，避免骚扰感。
   要看看 ta 上一次没回是什么时候吗？
   ```

## 关键约束

- summary 字段不超过 100 字。长篇细节可以鼓励伙伴用"语音→文字"快速记
- next_action 必填——这是下次跟进的钩子
- created_by 必填，区分"agent 推断"还是"partner 主动录入"，便于以后审计
- **绝不**把对话原文（partner 与客户的微信/电话内容）整段塞进 summary——
  只记要点。
- 写入失败时不重试超过 2 次，直接告诉伙伴
