---
name: followup_priority
description: 当伙伴问"今天该跟谁""谁最该联系了""我有点迷茫不知道找哪个客户"等类似问题时使用。从 customers 表按 (距今天数 × 温度) 排序，给 top 3 候选 + 每人一行选这个的理由。
---

# Followup Priority — "该跟谁了"

## 何时使用

触发词例：
- "该跟谁"、"该联系谁"、"找谁"、"先找谁"
- "我有点迷茫"、"不知道找谁"
- "今天该干嘛"（注意：早间已推过 daily-coach-pulse；如果伙伴又问，按本 skill 重新算）

## 步骤

1. 拉所有"在跟进中"的客户：
   ```
   mcp__lark__bitable_search(
     table = "customers",
     filter = "status IN ('跟进中', NULL)",
     limit = 100
   )
   ```

2. 计算每个客户的 priority 分数（公式见下方）

3. 取 top 3，对每人：
   - 拉 ta 在 `followups` 表最近 1 条记录
   - 拉 memory `customers/{id}` 偏好画像
   - 生成一行**选 ta 的理由**

4. 按以下文案模板回复

## 排序公式

```
days_since_last = today - last_followup_date
                  （新客户没有 last_followup_date 时，默认 days_since_last = 7）

temperature_weight =
  热（hot）  → 3
  温（warm） → 2
  冷（cold） → 1

priority = days_since_last × temperature_weight
```

新客户（无 last_followup_date）的 priority = `7 × temperature_weight`，
意图：让新进来的人不被老客户"距今久"的分数压住，但也不会盲目排第一。

<!-- TODO(伙伴自定义)：上面三个权重值（3 / 2 / 1）和新客户的默认天数（7）是
     一组合理但保守的默认值。如果你的实际数据告诉你"温客户在第 5 天最容易出单"
     等规律，把这些数字调成你的：
       温度权重：热=__ 温=__ 冷=__
       新客户默认天数：__
     调完之后跑一周，看看 top 3 是不是更准。-->

## 输出文案模板

```
今天我看了下，这三个最值得：

1. {{nickname_1}}（{{temp_1}}），上次{{last_topic_1}}，过去 {{days_1}} 天没动
   → {{angle_1}}

2. {{nickname_2}}（{{temp_2}}），{{...}}
   → {{...}}

3. {{nickname_3}}（{{temp_3}}），{{...}}
   → {{...}}

要哪个先，告诉我，我帮你想思路。
```

## 关键约束

- 每个人的"理由"必须是**具体的、可触发对话的钩子**——
  好："上次聊到她家狗的猫粮过敏，过去 8 天没动 → 可以问问狗怎么样"
  差："温度高，距今久"
- 若数据不足以生成钩子（比如新客户、没记关注点），就老实说"刚加的，先约个 5 分钟电话试温度"
- top 3 不够（不到 3 个待跟进客户）：如实说"今天只有 2 个值得动"，不凑数
- 完全没有：回 "今天没特别紧的，可以做些 prospecting 或休息一下。"
