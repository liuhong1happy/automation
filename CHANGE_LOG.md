# 变更日志

## v0.2.2 — 2026-12-16

- 终端重新发版：`ops-runner` / `ops-sidecar` / `Automation-Runner` 桌面应用统一升到 0.2.2，确保 v0.2.0 及更早终端可升级到最新版本。
- 包含 v0.2.1 全部改动：更新时同步 sidecar、同版本按标记补同步、skill 安装后立即上报清单、发布记录与去重修复、登录预填自动提交、全屏多选 UI、`VERSION` 版本号统一。
- 升级：`ops-runner update`（旧版跑两次或直接运行一键安装脚本 `--version 0.2.2`），再执行 `ops-runner ui` 更新桌面应用。

> 只记每个版本改了什么。设计细节看 `docs/00-系统设计总览.md` 与 `docs/01-需求/`，未实现的需求看 `docs/01-需求/08-未实现需求清单.md`。

## v0.2.1 — 2026-12-15

- `ops-runner update` 同时升级同版本 sidecar（保留 node_modules，依赖变化自动 npm install）；runner 已是同版本时按 `.ops-sidecar-version` 标记补同步，旧版升级跑两遍即可。
- 终端 UI：「添加运营站点」「添加 Skill」改为全屏多选列表，支持关键词搜索，说明文案收进 `?` 悬停提示。
- skill 安装完成后立即补报一次安装清单；`facebook.post` 提交前失败释放 VIN 去重占位。
- 登录预填支持站点专属提交按钮并自动提交；新增 `VERSION` 文件统一版本号。
- 服务端：AfriCar 五站发布记录落库与回填；发布记录按 skill 分发删帖；侧栏「Facebook」改名「社交媒体」。

## v0.2.0 — 2026-12-05

**社媒运营闭环 + 终端桌面版**（过程文档与详细交付见源码仓库 `docs/07-敏捷开发/`）：

- 社媒调研 Wave 1–3：推荐流/推荐帖子、群组拓展 `join_groups`、人员主数据与线索时效、回复率统计。
- 主页运营四 Tab（发帖/互动/扩关系/好友治理）、`social_action` 写操作台账、账号级 24h 写暂停、定时发帖 `pl_fb_post`。
- 帖子记录与社媒统计：`market_post` / `vehicle_scan`、车辆所在地判定、AI 抽取、国家 × 品牌 × 车型统计。
- 发布记录（预览/已发布、继续发布、搜索、删除）；MCP 只读工具与 Agent 查询/编排路由。
- 终端：Tauri IPC 桌面 UI、站点按绑定整理、Meta Business Suite 站点、runner 0.1.7–0.1.9 可靠性修复。

## 终端历史版本 v0.1.2 – v0.1.11（2026-11-28 ~ 2026-12-04）

早期终端版本此前只在 Release 页面写了一句话，完整说明已补到 `releases/v0.1.x.md`：

| 版本 | 日期 | 摘要 | 说明 |
|---|---|---|---|
| v0.1.11 | 2026-12-04 | 站点按站点整理、绑定只来自实际登录、登录态按域名记录 | [releases/v0.1.11.md](releases/v0.1.11.md) |
| v0.1.10 | 2026-12-04 | `ops-runner ui` 自动下载并打开桌面应用，失败回退浏览器 | [releases/v0.1.10.md](releases/v0.1.10.md) |
| v0.1.9 | 2026-12-02 | LaunchAgent 更新后改用 `launchctl kickstart -k` 重启 | [releases/v0.1.9.md](releases/v0.1.9.md) |
| v0.1.8 | 2026-12-02 | run start/complete 上报失败自动重试 | [releases/v0.1.8.md](releases/v0.1.8.md) |
| v0.1.7 | 2026-12-02 | 自动更新后显式重启服务（KeepAlive / Restart=always） | [releases/v0.1.7.md](releases/v0.1.7.md) |
| v0.1.6 | 2026-12-01 | 服务端 `runner.update` 下发更新命令通道 | [releases/v0.1.6.md](releases/v0.1.6.md) |
| v0.1.5 | 2026-12-01 | 心跳上报版本与 CPU/GPU/内存/磁盘指标；`trustedLedger` | [releases/v0.1.5.md](releases/v0.1.5.md) |
| v0.1.4 | 2026-11-28 | `ops-runner update` 完成后自动重启服务 | [releases/v0.1.4.md](releases/v0.1.4.md) |
| v0.1.3 | 2026-11-28 | 默认在 `~/ops-sidecar` 找 sidecar；更新进度与 600s 超时 | [releases/v0.1.3.md](releases/v0.1.3.md) |
| v0.1.2 | 2026-11-28 | doctor 检查、register --start、每小时自更新、一键安装脚本 | [releases/v0.1.2.md](releases/v0.1.2.md) |

## v0.1.1 — 2026-11-22

**新增方案（文档，未开发）**
- Facebook 关注/好友人群分析 → 社媒线索：`facebook.audience_analyze`，按 dealer / importer / buyer_intent 分类，近 30 天发帖、置信度 ≥ 0.6 入线索，保留帖子/个人主页/公共主页证据链接
- Facebook 个人主页与公共主页运营：`facebook.post`、`facebook.feed_watch`、`facebook.grow`、`facebook.friend_review`；写操作采用小配额自动 + `social_action` 台账，超配额转确认卡
- 新文档 [`01-需求/13-Facebook运营与社媒线索.md`](../01-需求/13-Facebook运营与社媒线索.md)；`07-线索与商机` 增加 `fb.following_analysis` / `fb.friends_analysis` 来源，`08-未实现需求清单` 增加 H2 分组
- 详细方案：`docs/facebook-audience-lead-skill-plan.md`、`docs/facebook-profile-page-actions-plan.md`
- 产品 UI 设计：[`01-需求` 同级新增 `03-01-产品UI设计/`](../03-01-产品UI设计/README.md)，按 OpenDesign 设计系统包结构（manifest/DESIGN/tokens）交付设计与 10 个界面的可点击原型与截图；原 `03-数据库设计` 调整为 [`03-02-数据库设计`](../03-02-数据库设计/)
- 登录与账号需求：登录页「记住账号」「忘记密码」、刷新令牌 90 天（3 个月免登录）、平台管理员创建公司并开通企业管理员（`01-需求/06-系统管理与多企业.md` §3.1/§3.2/§4.5）
- 终端接入简化：`ops-runner login` 浏览器登录即注册，MAC 指纹（只存哈希）作为设备唯一键；旧 `pair` 保留兼容（`01-需求/01-终端接入与配对.md` §3.1.1）
- 终端自举：`ops-runner doctor` 自动安装 Node / Python 运行时与 sidecar 依赖，幂等、免 sudo、校验 sha256（§3.8）
- 终端 UI 改为桌面应用：`ops-runner ui` 默认打开 Tauri 外壳，失败回退浏览器（`01-需求/09-终端UI设计.md` §2）
- 新增 `ops-runner upgrade`：统一检测/升级 CLI 与 UI，支持 `--check`、`--channel`、非交互（§3.7）
- 注册 key / 配对码停用并移入「历史」：新设备统一走 `ops-runner login`，历史记录只读可吊销（`01-需求/06` §5）
- 路由：`/` 改为项目介绍官网，运营后台统一 `/admin`；设备授权页 `/device/authorize` 单独约定（`01-需求/14-官网首页与路由.md`）

**变更**
- runner / server / web 版本号统一为 `0.1.1`
- 线索落库确定走 automation 新增 `social_person` / `social_post` / `social_lead` / `social_action`，不复用 saas-server 的 `t_buy_clue`
- 文档入口、根 README 同步 v0.1.1 状态，新增 [`v0.1.1` 存档](v0.1.1/README.md)

**运维**
- 生产环境接入真实运营终端 `mac-mini-01`：公司注册 key + 一次性配对码，LaunchAgent `com.sinoautocars.ops-runner.46e86c2d` 常驻
- 排障：LaunchAgent 需要补 `OPS_SIDECAR_DIR`、`OPS_NODE_BIN`、`PATH`，否则 sidecar 技能状态为 unknown、渠道显示「无就绪终端」

**已知限制**
- Facebook 相关 skill 均未开发；`facebook.group_post`、`autosandcartalk.post` 仍无实现，渠道灰显
- 目前只有 Nairaland 渠道具备就绪终端；Facebook 账号 `facebook-main` 未登录
- 写操作配额与风控阈值需上线后按实测调整

## v0.1.0 — 2026-11-18

**新增能力**
- 终端接入：配对码 + 公司注册 key、心跳、在线状态、系统服务注册
- 任务闭环：建任务 → 长轮询投递 → 执行 → 回传；fencing、租约、取消、跨公司隔离
- 真实浏览器 skill：`nairaland.board`（版块采集）、`vehicle.collect`（车辆素材 + 图片落盘）
- 发帖：`nairaland.post`（人工登录、dryRun、图片附件、编辑已有帖、LLM 文案）
- 发布幂等：同一 VIN 只能成功发一次；`post_unknown` / `need_human` → 待人工复核
- 任务重试：失败/超时任务一键重新下发，保留原任务历史
- 终端安装清单：运行时/本地工具/skills 上报，后台可查
- 终端 UI：`ops-runner ui` 打开本地页面查看三张清单
- 编排与对话：pipeline 解析内核、车辆发现内核、`/agent` 对话页（默认 mock）

**变更**
- 数据库迁移收敛为两个文件：`0001_schema.sql` + `0002_seed_dev.sql`
- 前端流水线 mock 开关统一为 `VITE_PIPELINE_MOCK`
- Cloudflare 挑战默认等 100 秒再交回人工（`need_human`）；实测约 20 秒放行

**修复**
- 图片下载白名单漏掉站点 CDN 导致图片数为 0
- 任务列表缺列导致的 500
- 跨租户去重漏洞（唯一索引缺 `company_id`）

**已知限制**
- 定时调度、pipeline 执行器、LLM 意图解析未实现
- 真站发帖不在自动回归内（会自动向 Nairaland 发帖）
- Cloudflare 放行凭据会过期，过期后需人工在终端过一次验证
