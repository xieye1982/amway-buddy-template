# 飞书自建应用设置

> 一次性配置，约 15 分钟。每个伙伴自己建一份。

## 1. 进飞书开放平台

打开 https://open.feishu.cn/app

点 **创建企业自建应用**

## 2. 基本信息

- 应用名称：`{你的名字}的直销搭档`
- 应用描述：「私人直销助理 agent」
- 应用图标：随意，建议用一只猫的图
- 主页地址：可空

点创建。

## 3. 启用机器人能力

进应用详情 → 左侧菜单 **添加应用能力** → **机器人**：开

## 4. 申请权限

左侧菜单 **权限管理**，开下列权限（不要多开，按最小授权原则）：

### 必须
- `im:message` — 接收消息
- `im:message:send_as_bot` — 发消息
- `bitable:app` — 多维表格读写
- `contact:user.id:readonly` — 拿你自己的 open_id（一次性）

### 可选（v1 不强制）
- `calendar:calendar:readonly` — 日历只读（如果想接日历）

> ⚠ **不要**开 `contact:contact` 等接触客户列表的权限。
> agent 是纯教练型，不应该有能力探活客户。

## 5. 事件订阅

左侧菜单 **事件订阅** → 选 **WebSocket 模式**（推荐，不需要公网 callback）

订阅事件：
- `im.message.receive_v1`（接收消息）

## 6. 安全设置

左侧菜单 **安全设置**：
- 重定向 URL：可空（WebSocket 模式不需要）
- IP 白名单：建议加上你 VPS 的 IP

## 7. 拿凭据（4 个）

左侧菜单 **凭证与基础信息**：

| 字段 | 长这样 | 在哪 |
|---|---|---|
| App ID | `cli_a1b2c3d4...` | 顶部 |
| App Secret | `xxx...` | 顶部，点"显示" |
| Verification Token | 32 字符串 | 安全设置标签页 |
| Encrypt Key | 16/32 字符串 | 安全设置标签页 |

把这 4 个**先记到密码管理器**里，init.sh 会一个个问。

## 8. 发布应用

左侧菜单 **版本管理与发布** → 点 **创建版本**
- 版本号：1.0.0
- 可见性：仅自己（直销搭档是私人助理，不应给团队其他人用同一份）

提交审核（管理员审批，可能要等几小时到一天）。

## 9. 拿你自己的 open_id

应用发布通过后，**先在飞书里把自己加成机器人的好友**（搜索 → 添加），
然后给机器人发"hi"。

机器人这时候还不会回（agent 还没启动），但**事件会触发 webhook**。
开发模式下能在飞书开放平台 → 调试工具 → WebSocket 调试看到 `sender.open_id`。

或者更简单：发完"hi"后，调一次 contact API：

```bash
curl -X POST 'https://open.feishu.cn/open-apis/auth/v3/tenant_access_token/internal' \
  -H 'Content-Type: application/json' \
  -d '{"app_id":"YOUR_APP_ID","app_secret":"YOUR_SECRET"}'
# 拿 tenant_access_token

curl -X GET 'https://open.feishu.cn/open-apis/contact/v3/users/find_by_department?department_id=0' \
  -H "Authorization: Bearer YOUR_TOKEN"
# 找到自己的 open_id（ou_xxx）
```

或者最简单：发布后 init.sh 跑起来，机器人收到第一条消息时会从日志里打印发送者 open_id，
那就是你的。先随便填一个占位，第一次失败后从日志里抄。

## 完成 ✓

把 4 个凭据 + open_id 准备好，回到 ONBOARDING.md 第 5 步跑 init.sh。

---

## 排雷

- **创建应用时报"已达数量上限"**：你飞书账号已经建了太多自建应用，去删几个不用的
- **权限审批迟迟不过**：联系飞书管理员（你团队的 IT），手动批
- **没拿到 Encrypt Key**：WebSocket 模式可以暂时不填，init.sh 会跳过
