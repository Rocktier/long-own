# HANDOFF · Longown Agent 协作与交接协议

> **角色与用法**：本文件是规划 Agent 与执行 Agent 之间的现役接口，保留当前基线、下一棒精确派发指令与从 Deeplog 继承的工程红线。
> **更新于**：2026-12-09 22:02（`1.0 (build 1)` + IAP 确认 `WAITING_FOR_REVIEW`；已确立「最严苛评审 + 海外盈利最大化」原则，并完成 **1.1 (`Dispatch 5`)** 商业化与增长规划）

---

## 1. Live Baseline（现役基线）

| 维度 | 当前事实 |
|---|---|
| 产品定位 | `Longown - Cost Per Day Tracker`（海外全区上架，**剔除中国大陆**；无账号纯本地 + iCloud 私有库 + 一次性买断 Pro） |
| 需求基线 | `Longown/PROJECT_BRIEF.md`、`Longown/task_plan.md`、`Longown/findings.md` |
| 视觉风格 | 借鉴同级目录 `Deeplog/Packages/DeeplogUI/Sources/DeeplogUI/DesignTokens.swift`（默认 `Blue Hour` `#0E1116` + `#9ED4F2`，浅色 `Sage` `#F5F2EB` + `#8CAD8C`）；8 套完整主题已落入 `Packages/LongownUI/Sources/LongownUI/Theme.swift` |
| 原型图（v2） | `/Users/danglei/Downloads/longown-prototype-v2/`（`01-items-home.png`、`02-add-sheet.png`、`03-item-detail.png`、`04-widgets.png` + `.fig`），已核验存在 |
| 代码与仓库 | `/Users/danglei/Documents/vibe coding/iOS/Longown`；`origin` = `https://github.com/Rocktier/long-own.git`（**public**，已推送）。仓库不含任何凭证；4 个 `ASC_*` secrets 已写入 GitHub Actions（2026-12-09） |
| 本机环境边界 | Swift 6.1.2 / Command Line Tools，无完整 Xcode 与 Simulator；`swift build/run` 与 `xcodegen 2.46.0` 可用；iOS 构建与测试依赖 GitHub Actions（`macos-26`） |
| 本机验证状态 | `CoreTests` 47/47、`DataTests` 26/26（含 PDF 头自检）、`swift build --package-path Packages/LongownUI`、`xcodegen generate`、`sync_localizations.py --check`（10 语 / 105 词条）、Python/Shell 语法检查全部通过 |
| Portal / ASC 状态 | 已注册 `com.rocktier.longown`、`com.rocktier.longown.widget`、`group.com.rocktier.longown`、`iCloud.com.rocktier.longown`，双 App ID 均已关联 App Group + CloudKit 并 Confirm；ASC App ID `6844368558`（174 国，剔除中国大陆）；IAP `com.rocktier.longown.pro` Apple ID `6844371362`、$6.99、10 语本地化、审核截图与 174 区可用性已配；**1.0 (build 1) 与 IAP 同提交单 `84cf3be9`，均 `WAITING_FOR_REVIEW`** |
| 云端 CI 状态 | `dispatch-3.5` 5-job `48298378401` **5/5 全绿**（暗色文字修复 + Icon 编译 + 10 屏截图）；master push CI `48308534922` 3/3 ✅；`archive-check` `48301663407` 通过（appex profile 含 `iCloud.com.rocktier.longown`）；master 已合入 `dispatch-3.5` |

---

## 2. Active Dispatch（下一棒指令 · Agent 直接执行）

### Dispatch 5 · 1.1 商业化重塑、留存召回与盈利深化（⚠️ 等 1.0 过审 `READY_FOR_SALE` 后再开 `feature/v1.1-monetization` 分支）

> **最高工作准则（严苛评审 & 盈利唯一）**：你就是 App Store 最严苛的评审与海外商业化操盘手。绝不迎合、不报喜不报忧；唯一目标是找真问题，让产品在非中国大陆海外市场赚到更多钱。

**1.0 审视找出的核心盈利与留存漏洞（必须在 1.1 解决）**：
1. **收紧免费限额 & 重建 Pro 付费墙（最致命转化漏洞）**
   - **现状问题**：`PlanLimits.free` 给到 **10 件 Active 物品** + 全模板分享 + 全部主题，普通用户凑齐 10 件大件后几乎无购买动力。
   - **1.1 改造**：将免费版 Active 上限从 10 件收紧至 **3 件**（**必须兼容 1.0 老用户**：已超出 3 件的允许查看/编辑/归档，但新增第 4 件必弹付费墙），并引入 **按需开启 3 天免费试用**（复用 Deeplog 已验证转化逻辑）。同时将 `Milestone Journey` 锯齿小票模板、`Collection Snapshot` 模板、6 套进阶主题与 PDF/CSV 导出划入 Pro 门禁（保留基础单品海报免费以维持拉新裂变）。
2. **补齐克制本地通知召回（解决「填完就忘」留存漏洞）**
   - 在物品即将跌破 `$1.00/day`、`Owned 365 days` 整数周年或保修到期前 30 天时，排程纯本地 `UNUserNotificationCenter` 通知（不搞每日骚扰），点击直达物品详情或海报分享页，直接拉高 D7/D30 留存与晒单率。
3. **东南亚 PPP 阶梯定价（ASC API）**
   - 在 `com.rocktier.longown.pro` 保持美/欧/日/韩 \$6.99 基准价的前提下，用 API 下调 `ID`/`VN`/`TH`/`PH`/`MY` 等东南亚市场价格档位，提升新兴市场付费转化。
4. **多币种汇总失真修复 + ASO 转化强化**
   - 当用户记录不同币种物品时，首页 `Daily Cost` 按主币种过滤或分组提示（避免 `$` 与 `¥` 直接相加）。
   - 补全 1.1 `en-US` `whatsNew` 完整文案；替换 1 张 6.9" 宣传图主视觉，放大展示 **物理锯齿小票海报 + 成本衰减曲线** 差异化卖点。
5. **真机全链路四项验收**
   - 拿 1.0 过审包或 1.1 TestFlight 在真机实测：实拍氛围 Hero、3D 微倾海报保存、Widget 实时刷新、iCloud 同步与 StoreKit 沙盒购买/恢复。

---

### Dispatch 3.5 & 4 · 1.0 首版开发与提审（✅ 已全部完成收口，`WAITING_FOR_REVIEW`）

> 实时核验（2026-12-09 22:00 `asc-status.yml` `48318521406`）：`1.0 | IOS | WAITING_FOR_REVIEW | AFTER_APPROVAL`、`build 1 | VALID`、`com.rocktier.longown.pro | WAITING_FOR_REVIEW`。具体执行记录归档于 `progress.md` 与下方 `Execution Receipt`。

> **极简人工原则（最高红线，持续有效）**：能不让用户操作就不让用户操作！网页建档、GitHub Secrets 配置、PPP 定价、元数据填写、上传截图与提审**一律由 Agent 通过 `ego-browser` 或 `gh`/API 脚本全权执行**；**用户仅负责账号登录与二次验证（2FA）**。

---

## 3. Execution Receipt（执行 Agent 完成任务后必填）

### 2026-12-09 · build 1 上传 + App + IAP 提审（WAITING_FOR_REVIEW）

- Last Task: `release.yml` build 1 → ASC `prepare` / `screenshots` / `submit`；撤回首次仅 App 的提交，改为 App + IAP 同单重提
- Verified: release `48302552120` ✅；**`build 1 | VALID | expired=False`**；`asc-release` 本地脚本 prepare/screenshots/submit 全成功
- ASC 关键 ID: 版本 `1d0407d4`；截图集 `b6108a8b`（10 张 `COMPLETE`）；IAP `6844371362`（`MISSING_METADATA` → `WAITING_FOR_REVIEW`）；合并提交单 `84cf3be9`；首次提交单 `bae8ccb3` 已 `COMPLETE`（撤回）
- 配置: 主分类 `PRODUCTIVITY`；版权 `© 2026 Rocktier`；内容版权 `DOES_NOT_USE_THIRD_PARTY_CONTENT`；免费价格 schedule；年龄分级全 NONE；App 隐私「不收集数据」已发布；隐私 URL `/privacy/longown`（11 语）；IAP $6.99 + 11 语本地化 + 174 区可用性
- 已知遗留: en-US `whatsNew` 被 ASC 锁定为 0（首版允许）；IAP 东南亚 PPP 未细分（当前美区基准自动换算）；`/privacy/longown` 页面已由用户在官网部署（200）
- 隐私政策交付: 官网 agent 用 `/Users/danglei/Downloads/longown-privacy-policy.md`；口径是「新增页 + 在总页加一行」，不改写 `/privacy`

### 2026-12-09 · 暗色修复复验 + App Icon + Secrets + 合并 + 签名体检

- Last Task: 修 `preferredColorScheme` 编译错误（移除不存在的 `followSystem`）→ 5-job 复验；生成第一性原理 App Icon 并入库；配置 4 个 ASC secrets；`dispatch-3.5` 合入 master；跑通 archive-check
- Verified CI: `48298378401` **5/5 全绿**（test-and-build / widget-compile / storekit-test / storekit-live / screenshots，截图 10 屏 + 2 张大字版）；肉眼确认暗色页文字已恢复亮白
- Verified Signing: `archive-check` `48301663407` ✅；扩展 profile 含 `iCloud.com.rocktier.longown`
- Commits: `8ddc361`（colorScheme 修复）→ `25d33c2`（Icon + Assets）→ `ee4ba52`（ASC 脚本/工作流 + 10 语文案）→ `c5ce79d`（分类）→ `73891a1`（workflow 索引刷新）→ `260abec`（ASO 图入库）
- Secrets: `ASC_KEY_ID` / `ASC_ISSUER_ID` / `ASC_PRIVATE_KEY` / `ASC_TEAM_ID` 已写入 `Rocktier/long-own`（Issuer `9748d1bb-1150-4a41-8580-aeaebb79c4c4`）
- ASO: `docs/asc/screenshots/aso-v1/annotated-01..10.png` 全 1320×2868，暖纸白带注释
- Notes: 5 条 workflow 全部注册（CI / Archive Check / Release / ASC Status / ASC Release）

### 2026-12-09 · sheet 单一 presenter 收口（CI 5/5 全绿）

- Last Task: 修既有隐患——详情页内「Edit」与 Add sheet 内付费墙仍是同 presenter 叠 sheet，会被 iOS 静默丢弃。改为每个 sheet 恰好一个 presenter：编辑 sheet 嵌套进详情 sheet；paywall + limit alert 嵌套进 Settings tab 与 Add sheet。
- Head Commit: `5f4d734`（`dispatch-3.5`）；CI run `48252401518` **5/5 全绿**（test-and-build / widget-compile / storekit-test / storekit-live / screenshots）
- Changes:
  - `ContentView`: `tabContent(showingPaywall:limitMessage:)`、`addSheetContent(editing:showingPaywall:limitMessage:)`、`paywallSheet(showingPaywall:limitMessage:)`；TabView 层删除 paywall / limit alert。
  - `AddItemSheet` / `PaywallView`: 新增 `onClose` 回调（嵌套 sheet 里 `dismiss()` 不可靠），Cancel / Close 优先走回调。
  - `ItemDetailView`: Edit 按钮加 `detail.edit`。
  - 新增 `SheetFlowUITests`：编辑 sheet 从详情打开→Cancel 返回详情；Settings→Pro→paywall 出现。
  - 新增 `Notice` 词条（10 语），`sync_localizations.py --check` 通过（113 条）。
- CI 修复插曲：`PaywallTapUITests` 依赖 `-uiTestPaywall` 在 TabView 层直弹 paywall（与单 presenter 冲突，run `48248781941` 红）。删除该启动参数，测试改走 Settings→Pro 真实路径。
- Pending: 免费 10 件上限→paywall 的 UI 路径未加自动化（造 10 件成本高，逻辑已由 `PlanLimits` 单测覆盖）。

### 2026-12-09 · CI 全绿（screenshots 修复完成）

- Last Task: 修 `screenshots` 唯一报错 `Share studio missing` 并连续修掉暴露出的三层后续问题
- Root Cause: ①详情 sheet 弹出时分享 `.sheet` 挂在 `TabView` 同 presenter → iOS 静默丢弃第二个 sheet（旧诊断已订正）；②嵌套后 `dismiss()` 在 toolbar 点击下不生效 → 显式 `onClose` 清绑定；③关分享回详情而非列表 → 新增 `detail.close`；④`.toolbar` 混排 `ToolbarItem` + 裸 `Button` 触发编译器诊断崩溃 → Edit 也包 `ToolbarItem`
- Verified: CI run `48228143131` **5/5 全绿**；截图 10 屏 + 2 张大字版齐全（01–10，含 `07-archived`、`10-paywall`）
- Head Commit: `f3e3fc9`（`dispatch-3.5`）
- Pending: 详情页内 `onEdit` 编辑 sheet、增表内 paywall 仍是同 presenter 叠 sheet 的同类隐患（未覆盖未修）；ASC secrets / release 流水线待用户侧配置

### 2026-12-09 · Dispatch 3.5 代码收口（待 CI 真值）

- Last Task: Dispatch 3.5 全部 0–6 代码项（截图测试修复、Daily Cost + Today's Drop、CostDecayChart、分享工作室升级、样本破冰、UI 质感与动效）；滚动吸顶压缩 / zoom 转场按可选增强暂缓
- 本机验证: `CoreTests 51/51`、`LongownUI swift build`、`xcodegen generate`、`sync_localizations.py --check`（10 语 112 条）
- Files Touched: `Packages/LongownCore/.../OwnershipEngine.swift`、`CoreTests/main.swift`、`Packages/LongownUI/.../{AmbientMotion,CostDecayChart,CostRateText,Components,ItemsView,ItemDetailView,ShareStudioView}.swift`、`Sources/LongownApp/{AppModel,ContentView}.swift`、`Sources/LongownUITests/LongownScreenshotUITests.swift`、`scripts/generate_localizations.py`、`Resources/Localizable.xcstrings`、`Localizations/*`
- Pending: 未配置 ASC secrets；`screenshots` / `storekit-live` / release 流水线待跑

- Last Task: 推送远端、Portal/ASC 建档、XCUITest 补全与 CI 修绿（跨 SDK / Swift 6 / 测试定位）
- Head Commit: `33284f4`（远端 `master`；本机因网络故障曾用 Git Data API 直推，SHA 同步待网络恢复）
- Verified Checks: 本机 `CoreTests 47/47` / `DataTests 26/26` / `LongownUI swift build` / `xcodegen generate` / `sync_localizations.py --check`（10 语 105 词条）；云端 `ci.yml` run `48001416759` success（`test-and-build` / `storekit-test` / `widget-compile` 全绿）
- Files Touched: `Package.swift`、`.gitignore`、`project.yml`、`Configuration.storekit`、`Packages/LongownCore/**`、`Packages/LongownData/**`、`Packages/LongownUI/**`、`Sources/{LongownApp,LongownShared,LongownWidget,LongownTests,LongownUITests}/**`、`Resources/Localizable.xcstrings`、`Localizations/en.lproj/Localizable.strings`、`.github/workflows/{ci,archive-check,release,asc-status}.yml`、`scripts/**`、`task_plan.md`
- Open Risks / Blockers:
  1. 远端仓库为 public：不得提交任何私钥、p8/p12、ASC 凭证或真实 secret；当前仓库仅含代码与占位/公开配置。
  2. GitHub Actions `ASC_*` secrets 仍由用户在网页侧配置，未落盘；未配置前 `archive-check` / `release` / `asc-status` 不可用。
  3. `ci.yml` 三个必跑 job 已全绿；`screenshots` / `storekit-live` 手动 run `48004785558` 已触发，待验收。
  4. 本机 git 曾因网络故障改用 Git Data API 推送；现已 `git fetch origin && git reset --hard origin/master` 同步，SHA 一致。
  5. IAP 的 PPP 分区定价尚未手工细化（当前沿用 Apple 自动换算）；提审前需复核东南亚价格。

---

## 4. Invariants & Hard Pitfalls（移植自 Deeplog 的不可破红线）

1. **SwiftData + CloudKit 硬规则**：所有 `@Model` 属性必须有默认值或为可选，严禁 `@Attribute(.unique)`；照片使用 `@Attribute(.externalStorage)` 压缩后存储，不可直接塞未压缩原图。
2. **StoreKit 2 真值规则**：`StoreManager` 必须通过 `EntitlementSource` 读取 `Transaction.currentEntitlements`，严禁写入本地 `UserDefaults` 解锁标记；XPC 拉取必须用非结构化硬超时（`TimeoutResumeGate`），不可用 `withTaskGroup`。
3. **Widget 与扩展隔离**：Widget Extension 不直接拉起沉重的 CloudKit 容器，主 App 每次变更物品状态后写 `WidgetSnapshot` 到 App Group `UserDefaults` 并触发 `WidgetCenter.shared.reloadAllTimelines()`。
4. **纯英文先行 + 多语言覆盖闸门**：所有 UI 英文文案需符合欧美 BIFL 习惯，进 `Resources/Localizable.xcstrings` 管理，绝不翻译 `accessibilityIdentifier` 与导出字段键名。
5. **无 Xcode 全托管发包红线（长期约束）**：本机没有 Xcode，禁止执行依赖本地 `xcodebuild` / `simctl` 的命令；iOS 编译、打包、签名、上传 ASC、状态查询全套流水线直接借鉴并复刻 `Deeplog/.github/workflows/`（`ci.yml`、`archive-check.yml`、`release.yml`、`asc-status.yml`）及 `Deeplog/scripts/prune_api_dev_certs.py`，在 GitHub Actions `macos-26` 上完成。
6. **分享即拉新红线（MVP 核心链路）**：分享海报系统（`ShareStudioView`）随 1.0 同步上线，必须精细打磨：支持多模板、一键隐私隐藏原价、3:4 / 9:16 切换、里程碑及退役结算时机触发，以高审美自然驱动社交传播。
7. **产品克制原则**：不出现消费焦虑文案、不推订阅制、不搞弹窗轰炸；把“越用越省、惜物长久”的正向反馈放在核心视觉层级。
