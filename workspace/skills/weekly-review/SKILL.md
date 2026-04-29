---
name: weekly_review
description: 仅由 cron `0 0 21 * * 0` 触发。统计本周数据，从 followups 表抽取一个亮点跟进与一个值得改进的跟进，挑选下周最该聚焦的 1 个客户，生成复盘卡片，写入 weekly_review 表。伙伴主动调用无效。
---

# Weekly Review — 周日复盘

## 何时使用

**ONLY** by cron `0 0 21 * * 0`（每周日 21:00）。
若伙伴在工作日主动想看周中状态，转给 `followup-priority`，不要本 skill。

## 步骤

1. **去重保护**：读 memory `weekly_review/last_week_start`。若等于本周一日期，abort。

2. **统计本周**（周一 00:00 到周日 23:59）：
   ```
   followups WHERE date BETWEEN week_start AND today
   customers WHERE first_contact_date BETWEEN week_start AND today  → new_prospects
   customers WHERE status_changed_to "已成交" BETWEEN ...            → closed_deals
   ```

3. **挑亮点**（highlight）：
   - 从本周 followups 里找 customer_reaction == "积极" 的那条
   - 若多条，挑客户温度上升的（温→热 / 冷→温）
   - 若都没有，老老实实说"本周亮点不强"

4. **挑可改进**（improvement）：
   - 找连续 2 次 "没回" 的客户
   - 或本周开了对话但 next_action 没填的（说明话没接好）
   - 措辞**不批评**：是观察，不是责备

5. **挑下周聚焦客户**（next_focus）：
   - 跑一次 `followup-priority` 公式
   - 选 priority 第一名作为"下周聚焦"
   - 给一句"为什么是这个"

6. **生成飞书互动卡片**（模板见下方）

7. **写入** `weekly_review` 表（cron 触发，无需确认）

8. **memory** `weekly_review/last_week_start = 本周一` 防重发

## 飞书卡片文案模板

```
本周复盘 · {{week_start_date}} ~ {{today}}

📊 数据
跟进：{{followup_count}} 次 ｜ 新客户：{{new_prospects}} ｜ 成交：{{closed_deals}}

✨ 本周亮点
{{highlight_text}}

🔍 值得留意
{{improvement_text}}

🎯 下周聚焦
{{next_focus_nickname}}（{{temp}}）— {{focus_reason}}

—
本周累了的话，今晚早点睡。下周一早 8:30 见。
```

## 关键约束

- 卡片整体不超过 200 字
- "值得留意"用观察语气，**绝不**用"你应该 / 你忘了"等批评句式——
  好："小李连续 2 次没回，可能不是好时机"
  差："你这周漏了小李"
- 若数据为空（新部署第一周）：发一句 "刚开始，周复盘从下周起。" 即可
- closed_deals 字段需要伙伴在 customers 表里手动改 status，agent 不替伙伴定义"成交"
