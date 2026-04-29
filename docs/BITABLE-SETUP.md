# Bitable 模板设置

> 复制母版到自己空间，约 5 分钟。

## 模板分享链接

模板维护者把链接贴到 [`bitable/template-link.md`](../bitable/template-link.md) 里。
形如：
```
https://xxx.feishu.cn/base/<APP_TOKEN>?from=copy
```

## 复制步骤

1. **打开链接**
2. 右上角点 **复制为我的多维表格**
3. 选保存到自己飞书空间下的某个文件夹（建议建一个叫"直销搭档数据"的文件夹）
4. 复制完后浏览器地址栏会变成你自己的 URL
5. **抄出 APP_TOKEN**：URL 里 `/base/` 后到 `?` 前的那一段，
   形如 `bascn_xxxxx` 或 `XbVxbasxxx`

## 验证表结构

打开你刚复制的 Bitable，应该看到 5 张表：

- [ ] customers（客户）
- [ ] followups（跟进记录）
- [ ] schedule（日程）
- [ ] talk_tracks（话术库）
- [ ] weekly_review（周复盘）

每张表的字段名应该是英文 snake_case（如 `customer_id`、`next_followup_date`）。
**如果有字段是中文**：进入字段编辑，把"字段名（API）"改成 `bitable/schema.md` 上的英文名，
否则 skill 写入会失败。

> 单选选项也必须严格匹配。例如 `temperature` 字段必须是「冷 / 温 / 热」三选一，
> 不能是「红 / 黄 / 绿」。

## 给应用授权

复制 Bitable 后，回到你的飞书自建应用：

应用详情 → **数据源 / 权限范围** → 把刚复制的 Bitable 加到允许访问的范围。
（这一步关键——不做的话 agent 调 bitable_search 会报 403。）

## 删除示例数据

母版里如果预填了示例客户行（用于让你看清表头），**复制完立刻删**——
那些不是你的客户。

## 完成 ✓

把 APP_TOKEN 准备好，回到 ONBOARDING.md 第 5 步。

---

## 排雷

- **复制时提示"无权限"**：母版分享链接需要"任何人可复制"权限。让模板维护者改设置。
- **复制后字段类型变了**：飞书 Bitable 偶尔会把"自动编号"复制成"数字"。手动改回。
- **APP_TOKEN 找不到**：地址栏看 `/base/<这部分>?`，就是它。
