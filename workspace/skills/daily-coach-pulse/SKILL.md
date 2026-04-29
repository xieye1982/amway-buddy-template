---
name: daily_coach_pulse
description: 在每日 8:30 cron 触发时调用，从 Bitable 拉取今天到期的跟进客户与日程事项，生成"今日值得做的三件事"飞书卡片并发给伙伴。仅由 cron 触发，伙伴主动调用无效。
---

# Daily Coach Pulse — 早间推送

## 何时使用
**ONLY** by cron `0 30 8 * * *`. 不响应人类直接调用——
若伙伴主动问"今天该做什么"，转给 `followup-priority` skill。

## 步骤

1. 检查去重：读 memory `daily_pulse/last_sent_date`。
   若等于 today，**直接 abort**，不重复发送。

2. 拉跟进数据：
   ```
   mcp__lark__bitable_search(
     table = "customers",
     filter = "next_followup_date == today AND status != '已成交'",
     limit = 5
   )
   ```

3. 拉日程：
   ```
   mcp__lark__bitable_search(
     table = "schedule",
     filter = "date == today AND status == '计划'",
     limit = 3
   )
   ```

4. 选择"三件事"：
   - 时间敏感事项（schedule 里有具体时间的）必入
   - 然后按温度排序补客户：热 > 温 > 冷
   - 取 max 3 件
   - 不足 3 件如实说："今天就 X 件" 而不是凑数

5. 渲染飞书互动卡片（见下方模板），通过 `mcp__lark__im_send_message` 发给 `{{partner_feishu_open_id}}`

6. 写入 memory `daily_pulse/last_sent_date = today`

## 飞书卡片模板（JSON 大致结构）

```json
{
  "config": { "wide_screen_mode": true },
  "header": {
    "title": { "tag": "plain_text", "content": "{{date}} 今天值得做的三件事" },
    "template": "blue"
  },
  "elements": [
    { "tag": "div", "text": { "tag": "lark_md", "content": "**1. {{event_or_customer_summary_1}}**\n{{reason_1}}" } },
    { "tag": "hr" },
    { "tag": "div", "text": { "tag": "lark_md", "content": "**2. ...**" } },
    { "tag": "hr" },
    { "tag": "div", "text": { "tag": "lark_md", "content": "**3. ...**" } },
    { "tag": "action", "actions": [
      { "tag": "button", "text": { "tag": "plain_text", "content": "做完了 1" }, "value": { "action": "mark_done", "item": 1 } },
      { "tag": "button", "text": { "tag": "plain_text", "content": "做完了 2" }, "value": { "action": "mark_done", "item": 2 } },
      { "tag": "button", "text": { "tag": "plain_text", "content": "做完了 3" }, "value": { "action": "mark_done", "item": 3 } }
    ]}
  ]
}
```

## 文案规范

- 称呼用 nickname；**禁止**显示客户全名 + 电话
- 每件事一行**理由**，回答"为什么是今天"——
  好：「上次聊到她家狗的猫粮过敏，过去 8 天没动 → 可以问问狗怎么样」
  差：「张姐到了下次跟进时间」
- 整段不超过 120 字
- 不发 emoji 风暴；最多一个开头 emoji（可省）

## 边界

- 一天最多发一次（memory 去重）
- 卡片中不能包含客户全名 + 电话；只用昵称
- 若 Bitable 拉取失败：发简短 fail-loud 文本，不重试超过 2 次
- 若今天没事可做：发 "今天是空档，养好状态就够了。"
