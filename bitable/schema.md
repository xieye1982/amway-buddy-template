# Bitable Schema — 5 张表的字段定义

> 这是**人读规范**，不是机器配置。
> 飞书多维表格的字段需要在 UI 里手工建（或复制我们提供的模板，见 `template-link.md`）。

部署时优先**复制模板**而不是手动建表——保证字段类型、单选选项严格一致，避免 skill 写入失败。

---

## 表 1：`customers`（客户主表）

| 字段名 | 类型 | 必填 | 说明 |
|---|---|:-:|---|
| `customer_id` | 自动编号 | ✓ | 主键，Bitable 自动生成 |
| `name` | 文本 | ✓ | 真实姓名/称呼 |
| `nickname` | 文本 | ✓ | 卡片里安全提及用（不会显示电话/全名） |
| `source` | 单选 | ✓ | 选项：`介绍人` / `活动` / `线上` / `老客户带` / `其他` |
| `referrer` | 文本 |  | 介绍人姓名（source 为「介绍人」「老客户带」时填） |
| `first_contact_date` | 日期 | ✓ | 首次接触 |
| `temperature` | 单选 | ✓ | 选项：`冷` / `温` / `热` |
| `status` | 单选 | ✓ | 选项：`跟进中` / `已成交` / `暂停` / `流失` |
| `interests` | 多行文本 |  | 关注点 / 钩子（≤30 字推荐） |
| `last_followup_date` | 日期 |  | 由 followup-record skill 自动写入 |
| `next_followup_date` | 日期 |  | 下次提醒日（由 prospect-intake / followup-record 写） |
| `tags` | 多选 |  | 自定义标签（部署后由伙伴累积） |

### 单选选项必须严格匹配的字段（写入失败 #1 原因）
- `source`、`temperature`、`status` 三个字段的选项值必须与上表中文严格一致
- 不要用"红 / 黄 / 绿"代替"热 / 温 / 冷"，否则所有 skill 失效

---

## 表 2：`followups`（跟进记录）

| 字段名 | 类型 | 必填 | 说明 |
|---|---|:-:|---|
| `followup_id` | 自动编号 | ✓ | |
| `customer_id` | 关联 customers | ✓ | |
| `date` | 日期 | ✓ | |
| `channel` | 单选 | ✓ | 选项：`微信` / `电话` / `见面` / `群里` / `其他` |
| `summary` | 多行文本 | ✓ | 简短描述 ≤100 字 |
| `customer_reaction` | 单选 | ✓ | 选项：`积极` / `平淡` / `抗拒` / `没回` |
| `next_action` | 文本 |  | 下一步动作 |
| `created_by` | 单选 |  | 选项：`agent` / `partner`（区分录入来源） |

---

## 表 3：`schedule`（日程）

| 字段名 | 类型 | 必填 | 说明 |
|---|---|:-:|---|
| `event_id` | 自动编号 | ✓ | |
| `date` | 日期时间 | ✓ | 含时间 |
| `title` | 文本 | ✓ | |
| `type` | 单选 | ✓ | 选项：`约见` / `培训` / `活动` / `其他` |
| `customer_id` | 关联 customers |  | 可空（培训/活动不绑客户） |
| `status` | 单选 | ✓ | 选项：`计划` / `完成` / `取消` |

---

## 表 4：`talk_tracks`（话术库）

> v1 留空。伙伴用了几次发现某段话特别管用，回填进来。
> v1.1 会做"话术效果聚类学习"，前提是这张表有数据。

| 字段名 | 类型 | 必填 | 说明 |
|---|---|:-:|---|
| `id` | 自动编号 | ✓ | |
| `scenario` | 单选 | ✓ | 选项：`初次邀约` / `体验后跟进` / `处理抗拒` / `复购` / `其他` |
| `text` | 多行文本 | ✓ | 话术内容 |
| `effectiveness` | 评分（1-5） |  | 用过的体感打分 |
| `notes` | 多行文本 |  | 适用人群 / 用过的场景 |

---

## 表 5：`weekly_review`（周复盘 — agent 写入）

| 字段名 | 类型 | 必填 | 说明 |
|---|---|:-:|---|
| `week_start` | 日期 | ✓ | 周一日期 |
| `followup_count` | 数字 | ✓ | |
| `new_prospects` | 数字 | ✓ | |
| `closed_deals` | 数字 | ✓ | |
| `highlight` | 多行文本 |  | 本周亮点 |
| `improvement` | 多行文本 |  | 值得留意（语气：观察，不批评） |
| `next_focus_customer_id` | 关联 customers |  | 下周聚焦客户 |
| `created_at` | 创建时间 | ✓ | Bitable 自动 |

---

## 字段命名约定

- 字段名一律 **snake_case 英文**——agent 在生成 SQL-like 查询时不会被中文字段名绊倒
- 表名也一律小写英文复数（`customers` / `followups` 等）
- Bitable UI 里可以加中文别名/注释，但**底层 field name 必须是英文**

> 如果你创建表时 Bitable 自动给中文字段名，**手动改 field name 为上表的英文**，否则所有 skill 写入会失败。
