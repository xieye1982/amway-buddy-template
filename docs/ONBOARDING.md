# Onboarding 指南

> 给新伙伴的完整上车流程。预计 30 分钟，慢的可以一小时。
> 如果中间任何一步卡住，先看 `TROUBLESHOOTING.md`，再问团队负责模板的人。

## 你需要准备好

- [ ] 一台 VPS（Linux）。最低 1 GB RAM，1 vCPU 足够。
  阿里云 / 腾讯云 / Hetzner / DigitalOcean / 任何能装 Docker 的都行。
- [ ] 自己的飞书账号（与你团队同租户域）
- [ ] 一台能 SSH 到 VPS 的电脑
- [ ] Anthropic API Key（或 OpenAI / Google 等。openclaw 支持多家。）

---

## Step 1：装 openclaw

SSH 到你的 VPS。

```bash
curl -sSL https://docs.openclaw.ai/install.sh | bash
```

脚本会引导你装好 openclaw、配 model provider key。
完成后跑 `openclaw status` 应该显示 gateway running。

> 详细安装方式见 https://docs.openclaw.ai/install/

## Step 2：clone 模板

```bash
git clone <your-team-org>/amway-buddy-template.git ~/buddy
cd ~/buddy
```

## Step 3：飞书自建应用

按 [`FEISHU-APP-SETUP.md`](FEISHU-APP-SETUP.md) 一步步建。
完成后你应该有：

- App ID（`cli_xxx`）
- App Secret
- Verification Token
- Encrypt Key
- 你自己的 open_id（`ou_xxx`）

## Step 4：复制 Bitable 模板

按 [`BITABLE-SETUP.md`](BITABLE-SETUP.md) 复制模板到自己飞书空间。
完成后你应该有：

- Bitable App Token（形如 `bascn_xxx` 或 `XbVxbasxxx`）

## Step 5：跑 init.sh

```bash
cd ~/buddy
./scripts/init.sh
```

它会问你：
1. 姓名、城市、入行年份、主推产品领域
2. 客户群画像（一段文字）
3. 团队信息（培训时间、上线等）
4. 飞书凭据（4 个）和你自己的 open_id
5. Bitable App Token

跑完后所有配置就位。

> init.sh 是幂等的——再跑一次会问你"已存在，是否覆盖"，可以中断重跑。

## Step 6：启动

```bash
openclaw start
```

后台运行：
```bash
openclaw daemon start
```

## Step 7：第一次问候

打开飞书，找你刚建的"XX 的直销搭档"机器人，发一句"你好"。

**应该收到**：一段温暖搭档风格的自我介绍，告诉你：
- ta 是谁、做什么、不做什么
- 早上 8:30 会有早间推送
- 你可以问"该跟谁了"、"X 怎么跟"等

**如果没收到**：跑 `./scripts/healthcheck.sh`，看哪里红了。

## Step 8：录入第一个客户

发："加个新客户。"

agent 会按 prospect-intake skill 引导你录入。完成后，
试着发："今天该跟谁了？"——验证 followup-priority 能正确返回。

## Step 9：等明天的早间推送

明天早上 8:30 应该收到第一条"今日值得做的三件事"卡片。
如果没收到，跑：
```bash
openclaw cron list           # 确认 cron 已注册
openclaw logs --tail 50      # 看最近日志
```

---

## 你已经上车了

后续：
- 客户多起来后，每周日晚 21:00 会自动收到周复盘
- 任何时候想问 agent，直接在飞书私聊里说就行
- 要改 agent 的口吻或行为，看 README "哪里改什么"段

## 备份建议

每周跑一次：
```bash
~/buddy/scripts/backup.sh
```
把 `backups/buddy-backup-XXX.tar.gz` 复制到 VPS 之外（飞书自己的文件库 / 私人云盘）。
