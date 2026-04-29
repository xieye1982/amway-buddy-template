# amway-buddy-template

> 给安利直销伙伴用的私人搭档 agent 模板
> 部署到自己的 VPS 上，30 分钟拥有一个 7×24 在飞书私聊里的私人教练

## 一图速览

```
飞书私聊（伙伴你自己）
        ↕
   openclaw on VPS（你自己的）
        ↕                  ↕
   workspace             Lark MCP
   ├ SOUL（人设）            ↕
   ├ AGENTS（操作）       飞书 Bitable
   └ skills/              （你的客户/跟进/日程）
     ×7
```

**它做什么**：早上 8:30 推送"今日值得做的三件事"；问 ta "X 怎么跟" 给 3 个角度+草稿；
帮你录新客户、记跟进、周日复盘。**纯教练型**——它只在你私聊里出现，**永不联系你的客户**。

**它不做什么**：不替你发消息给客户；不计算业绩；不跨人看其他伙伴的数据。

---

## 5 步部署（30 分钟）

```bash
# 1. VPS 上装 openclaw
curl -sSL https://docs.openclaw.ai/install.sh | bash

# 2. clone 模板
git clone <this-repo> ~/buddy && cd ~/buddy

# 3. 飞书与 Bitable 准备（一次性，~15 分钟）
# 看 docs/FEISHU-APP-SETUP.md 和 docs/BITABLE-SETUP.md

# 4. 一键初始化
./scripts/init.sh
# 它会问你姓名、城市、飞书凭据等，并把所有文件配好

# 5. 启动并测试
openclaw start
# 在飞书里给"你的直销搭档"机器人发"你好"
```

详细步骤见 [`docs/ONBOARDING.md`](docs/ONBOARDING.md)。

---

## 文件结构

```
.
├── workspace/              # openclaw 工作区（init.sh 会软链到 ~/.openclaw/workspace）
│   ├── SOUL.md             # 人格层 — 怎么说话、绝不做什么
│   ├── AGENTS.md           # 操作 SOP — 什么时候做什么
│   ├── IDENTITY.md         # 部署时填你的事实（init.sh 引导）
│   └── skills/             # 7 个 skill
├── config/
│   ├── cron.yaml           # 三个定时：8:30 推送 / 19:00 收工 / 周日 21:00 复盘
│   ├── hooks.yaml          # 边界 hooks
│   └── *.template          # 凭据占位（init.sh 渲染为 yaml）
├── bitable/
│   ├── schema.md           # 5 张表的字段定义
│   └── template-link.md    # 飞书 Bitable 模板分享链接
├── scripts/
│   ├── init.sh             # 一键初始化
│   ├── healthcheck.sh      # 诊断
│   └── backup.sh           # 备份 memory
└── docs/
    ├── ONBOARDING.md       # 详细上车指南
    ├── FEISHU-APP-SETUP.md # 飞书自建应用步骤
    ├── BITABLE-SETUP.md    # Bitable 模板复制步骤
    └── TROUBLESHOOTING.md
```

## 哪里改什么

| 想改什么 | 改这里 |
|---|---|
| agent 的语气 / 边界 | `workspace/SOUL.md` |
| 业务流程 / 触发规则 | `workspace/AGENTS.md` |
| 推送时间 / 频次 | `config/cron.yaml` |
| 跟进默认间隔（热=3 / 温=7 / 冷=14） | `workspace/skills/prospect-intake/SKILL.md` |
| 跟进优先级公式 | `workspace/skills/followup-priority/SKILL.md` |
| Bitable 字段 | 飞书里改表 + `bitable/schema.md` |
| 自己的事实（姓名、城市等） | `workspace/IDENTITY.md`（或重跑 init.sh） |

---

## 常见问题

> Q: agent 没收到我发的"你好"？

跑 `./scripts/healthcheck.sh`。常见原因见 `docs/TROUBLESHOOTING.md`。

> Q: 我能让 agent 自动给客户发消息吗？

**不能，且不会做**。本模板的核心边界是"纯教练型"——agent 只对你说话。
如果你想要这个，请考虑别的工具，并自己评估合规与反骚扰风险。

> Q: 多个伙伴能共用一个 VPS 吗？

技术上可以（每人独立 Linux 用户 + 独立 openclaw 实例 + 独立端口），但 v1 不官方支持。
默认是一人一 VPS。

---

## License & 维护

模板本体是你团队的私有资产。每个伙伴的 Bitable / memory / IDENTITY 都是 ta 个人的，
即使共用模板，**数据完全隔离**。

模板更新：`git pull` 后跑 `./scripts/init.sh`（幂等，不会丢你已有的 IDENTITY）。
