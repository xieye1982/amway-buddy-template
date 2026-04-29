# 排雷手册

> 部署后或运行中遇到问题，按症状查。
> 第一反应：先跑 `./scripts/healthcheck.sh`。

---

## 症状：发"你好"机器人不回

### 检查 1：openclaw gateway 跑没跑
```bash
openclaw status
```
若不是 running：`openclaw start`。

### 检查 2：飞书 channel 注册了没
```bash
openclaw channels list
```
应该看到 feishu。如果没有：
```bash
openclaw channels login --channel feishu
```
跟着扫码。

### 检查 3：你发的消息真的到了机器人吗
```bash
openclaw logs --tail 50 --channel feishu
```
看到没？没看到 → 飞书事件订阅没配好（回去看 `FEISHU-APP-SETUP.md` 第 5 步）。

### 检查 4：是不是被 hook 拦了
```bash
openclaw logs --tail 20 --filter "check-sender"
```
如果看到"拒绝来自 ou_xxx"——你的 PARTNER_FEISHU_OPEN_ID 配错了。
跑：
```bash
openclaw secrets get PARTNER_FEISHU_OPEN_ID
# 对比一下日志里出现的 sender ou_xxx
openclaw secrets set PARTNER_FEISHU_OPEN_ID ou_xxxxxx   # 改成对的
```

---

## 症状：早间推送没收到

### 检查 1：cron 注册了
```bash
openclaw cron list
```
应该看到 `daily_coach_pulse`、`end_of_day_check`、`weekly_review`。
没有 → 重新跑 `openclaw cron install --config ~/.openclaw/cron.yaml`

### 检查 2：时区
```bash
date
echo $TZ
```
VPS 时区应该是 Asia/Shanghai。如果不是：
```bash
sudo timedatectl set-timezone Asia/Shanghai
```

### 检查 3：今天的去重 memory
如果你在 9 点重启了 openclaw，cron 可能错过了 8:30。手动触发一次：
```bash
openclaw cron run daily_coach_pulse
```

### 检查 4：今天没数据
如果 customers 里没有 `next_followup_date == today` 的客户，且 schedule 里今天没事——
agent 会发 "今天是空档" 而不是三件事。这是正常行为。

---

## 症状：调 Bitable 报错

### 错误："无权限访问"（403）
飞书自建应用没把你这个 Bitable 加到数据源 / 权限范围。
回 `BITABLE-SETUP.md` 最后一步。

### 错误："字段不存在"
你 Bitable 里某个字段名不是英文 snake_case，或者复制母版后字段名变了。
对照 `bitable/schema.md` 改回英文 API 字段名。

### 错误："单选值不在选项内"
Bitable 单选字段的选项与 schema.md 不一致（比如 `temperature` 写的是"高/中/低"而不是"热/温/冷"）。
进 Bitable 字段配置，把选项改成与 schema.md 一致。

### 错误："rate limit"
飞书 API 限流。指数退避 hook 应该自动重试。如果频繁出现：
- 检查是不是有 cron 在死循环（`openclaw logs | grep cron`）
- 短期解决：等几分钟

---

## 症状：agent 说话不像 SOUL 描述的样子

### 检查 1：SOUL.md 真的加载了
```bash
ls -la ~/.openclaw/workspace/SOUL.md
```
是符号链接？`init.sh` 应该建好了链接。如果是空文件 → 重跑 init.sh。

### 检查 2：占位符替换
```bash
grep "{{partner_name}}" ~/.openclaw/workspace/SOUL.md
```
SOUL.md 里 `{{partner_name}}` 是模板占位，openclaw 加载时应该用 secrets 里的 PARTNER_NAME 替换。
如果替换没生效：
```bash
openclaw secrets get PARTNER_NAME
```
确认值不是空。

### 检查 3：是不是改了 SOUL 但没重启
SOUL 改后通常需要 restart：
```bash
openclaw restart
```

---

## 症状：Lark MCP 调不通

```bash
openclaw mcp list
openclaw mcp logs lark --tail 50
```

常见原因：
- npm 包名错（看 `config/lark-mcp.yaml.template` 注释里的候选包名，挑一个能 npm install 的）
- 飞书 token 过期：MCP 应该自动刷新，但旧版可能不会。重启 MCP：
  ```bash
  openclaw mcp restart lark
  ```

---

## 症状：占用磁盘越来越大

memory 引擎会不停积累。看大小：
```bash
du -sh ~/.openclaw/workspace/memory
```

超过 500 MB 时考虑清理：
```bash
openclaw memory prune --older-than 90d   # 90 天前的画像可清
```

---

## 完全 reset（最后手段）

```bash
openclaw stop
openclaw cron uninstall
openclaw mcp remove lark
openclaw channels logout --channel feishu

# 清掉 workspace 软链
rm -rf ~/.openclaw/workspace

# 重跑
cd ~/buddy && ./scripts/init.sh
```

⚠ memory 不会被清。如果连 memory 也想清：
```bash
rm -rf ~/.openclaw/workspace/memory
```
（但这意味着所有客户偏好画像没了——只有 Bitable 的"硬数据"还在）

---

## 还是不行？

收集这些信息发给团队负责模板的人：
```bash
openclaw doctor > /tmp/doctor.log 2>&1
openclaw logs --tail 200 > /tmp/logs.log 2>&1
./scripts/healthcheck.sh > /tmp/healthcheck.log 2>&1
```
然后把这三个文件打包发出去（**注意先扫一遍有没有手机号/客户名等敏感信息**，
有就先脱敏）。
