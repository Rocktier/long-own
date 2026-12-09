# HANDOFF · Longown Agent 协作与交接协议

> **角色与用法**：本文件是规划 Agent 与执行 Agent 之间的现役接口，保留当前基线、下一棒精确派发指令与从 Deeplog 继承的工程红线。
> **更新于**：2026-12-09（**1.0 与 Longown Pro 均已提交审核 `WAITING_FOR_REVIEW`**；build 1 `VALID`；App Icon、10 张带注释宣传图、4 个 ASC secrets、App 隐私「不收集数据」全部就绪）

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

### Dispatch 3.5 · 产品亮点与分享体验打磨（先于发包前执行，消除「普通计算器感」）

> **当前诊断**：工程与 CI 骨架完整，但功能表现偏「冷冰冰的表格计算器」，缺情绪记忆点与强分享冲击力；且 `Packages/LongownUI/Sources/LongownUI/ShareStudioView.swift` 第 77–80 行存在 `3:4` 与 `9:16` 标签绑定反转 Bug（`tall=true` 时画框为 `270×480` 即 `9:16`，tag 却标为 `3:4`）。趁尚未配置 Secrets 打包前完成以下 **0 → 6** 项工作：

0. **修复 `screenshots` 唯一报错（run `48004785558`）**
   - 排查并修复 `Sources/LongownUITests/LongownScreenshotUITests.swift:102` 报错 `Share studio missing`（确认 `ItemDetailView` / 分享入口按钮与 `ShareStudioView` 元素定位及转场/滚动可达性）。

1. **修 Bug + 正向情绪核心指标（Items 首页）**
   - 修复 `ShareStudioView` 的 `3:4` / `9:16` 宽高比 tag 反转问题。
   - 将首页汇总卡 `Daily Burn` 改为正向表达 `Daily Cost`（或 `Daily Value`），并计算显示 **今日自然摊薄降幅（Today's Drop）**：对比昨日与今日全盘总日均差值（例如 `-$0.04 vs yesterday`），让用户每天打开都能看到「什么都不做，资产成本仍在自动变便宜」。
2. **标志性视觉组件：成本衰减曲线（ItemDetailView）**
   - 在物品详情页加入 `CostDecayChart`（用 SwiftUI `Path` / `Swift Charts` 绘制从 `Day 1` 原价峰值一路俯冲贴地的衰减曲线，虚线标出已跨过或即将到达的整数目标如 `$1.00/day`），并附 **总降幅百分比**（如 `99.8% down from Day 1`），打造脱离平庸列表的核心视觉记忆点。
3. **分享工作室（ShareStudioView）晒单质感升级**
   - `Milestone Journey` 模板新增 **衰减对比指标**（`Day 1` → `Today` + 降幅 %）与 **生活等价锚点**（如 `< $1/day` 提示），强化小红书/IG/X 晒单传播张力。
   - `Single Item` 有实拍图时采用「全幅实拍背景 + 底部深色渐变压暗 + 大字数字对比」杂志级排布，同步验证 `Hide purchase price` 开启后数字与版式完美衔接。
4. **首启破冰体验（空状态可一键加载示例）**
   - `ItemsView` 空状态除 `+ Add First Item` 外，新增次要按钮 `Load Sample Gear`（一键写入 2 件经典示例物品，如 MacBook Pro & 降噪耳机），让首次下载用户 3 秒内看懂曲线、日均降幅与分享海报，之后可一键删除。
5. **高辨识度 UI 质感升级（纯 SwiftUI 原生实现，受 `AmbientMotion.isUITesting` 守卫）**
   - **实拍氛围顶图 Hero（`ItemDetailView`）**：有实拍图时顶部改为模糊微光氛围底 + 圆角主图悬浮 + 超大号日均叠层排版；无图时用主题低饱和微渐变 + SF Symbol 轮廓。
   - **机械翻页跳字 + 触感反馈**：金额与天数使用 `.contentTransition(.numericText(countsDown: true))` 配合 `.sensoryFeedback(.impact(weight: .light), trigger: ...)`（点击 `+1 Use` 或切换时生效）。
   - **首页卡片「养成刻度环」**：每张物品卡片右侧日均价旁增加 18pt 极简细环，反映向下一里程碑推进进度；跌破 `$1.00/day` 满环点亮 `#9ED4F2` 微光。
   - **物理「锯齿小票 / 资产吊牌」海报（`ShareStudioView`）**：用自定义 SwiftUI `Shape` 绘制锯齿边缘 + 顶部吊牌打孔 + 等宽条码装饰条，将 `Milestone Journey` 做成真实可晒的物理长期持有小票。
   - **封面卡片缩放转场（可选增强）**：在 `ItemsView` → `ItemDetailView` 间加入 `@Namespace` + `matchedGeometryEffect`（或 iOS 18 `.navigationTransition(.zoom)` 可用性分支），确保不破坏多语言 XCUITest 元素定位。
6. **极致动效与编辑级审美微雕（Apple Design Award 级打磨，全受 `AmbientMotion.isUITesting` 与 `reduceMotion` 守卫）**
   - **3D 微倾与高光掠过（`ShareStudioView` / Hero 卡）**：手指按住分享海报拖动时产生 ±6° `rotation3DEffect` 倾角，表面划过 8% 透明斜向金属/相纸高光，松手 spring（`response: 0.45, dampingFraction: 0.72`）弹性回正。
   - **衰减曲线顺滑描边（`CostDecayChart`）**：进入详情页时曲线用 `Path.trim(from: 0, to: 1)` 在 `0.65s`（`easeOut`）内从 Day 1 高点俯冲滑落至今日低点，末端圆点仅做单次微脉冲（禁用 `repeatForever`）。
   - **金融级多字号金额排版 + 同心圆角**：金额改为三级排版（币符缩至 55% 顶对齐 + 整数大号 Semibold + 小数缩至 70% 且 75% 透明度）；卡片嵌套严格遵守同心圆角（`innerRadius = outerRadius - padding`）。
   - **「退役 / 卖出」静谧印章结案仪式**：标记 `Retired` / `Sold` 时以极简线框印章轻落（如 `RETIRED · DAY 620`）+ `.sensoryFeedback(.success)` + 画面微暗定格，顺势浮出分享卡预览，禁用浮夸彩带。
   - **滚动吸顶压缩与错落入场**：首页上滑时顶部 `Daily Cost` 平滑缩进导航栏；切换 `Active / Archived` 时卡片以 `0.03s` 错落延迟 + `8pt` 微位移柔和进场。

---

### Dispatch 4 · Phase 5 合入主干、签名体检、打包上传与提审

> **状态（2026-12-09）**：步骤 0–4 全部完成——暗色复验、Icon、合入 master、secrets、archive-check、build 1、10 张 ASO 图、App 隐私、App + IAP 提审；剩余：等审核、真机四项、IAP 东南亚 PPP 细化。

> **极简人工原则（最高红线）**：能不让用户操作就不让用户操作！网页建档、GitHub Secrets 配置、PPP 定价、元数据填写、上传截图与提审**一律由 Agent 通过 `ego-browser` 或 `gh`/API 脚本全权执行**；**用户仅负责账号登录与二次验证（2FA）**（遇登录态过期即 `await task.handOff()` 请用户登录后恢复接管）。

> 注：`Dispatch 3.5` 已在 `dispatch-3.5` 分支达成 `48252401518` 5/5 全绿。按 **0 → 4** 推进：

0. **重跑 `screenshots` 复核暗色文字修复 + 设计生成第一性原理 App Icon（OpenPencil）+ 合入 `master`**
   - **视觉修复复验**：已发现 `48252401518` 截图中深色主题下 `.primary` 文字呈黑色（`ContentView.swift` 缺少 `.environment(\.colorScheme, ...)` 与 `.preferredColorScheme(...)`），已顺手修复；请触发一次 `screenshots` 验证所有深色页面文字均恢复亮白清晰后，再将 `dispatch-3.5` 合入 `master`。
   - **第一性原理 App Icon（1024×1024，用本机 `openpencil` 绘制）**：
     - **核心符号**：`Cost ÷ Time` 的抽象几何化——一条从左上高点 `(270, 250)` 顺滑俯冲、渐近贴平至右下地平线 `(760, 740)` 的反比例衰减曲线（粗 52px 圆角端头），下方配一条极淡 14% 透明冰蓝水平基准线。一图双关：既是 **`Longown` 首字母 `L` 的优雅几何变体**，也是 **时间将成本摊薄成轻盈** 的本质曲线。
     - **家族视觉令牌**：直角 1024×1024（无圆角透明边，由 iOS 自动切圆角），背景为 `Blue Hour` 深海夜蓝渐变 `#0E1116`（左上）→ `#161E29`（右下）；主曲线采用冰蓝 `#9ED4F2` → 浅冰白 `#D8EFFC` 渐变，曲线右侧末端嵌一颗 22px 亮白高光圆点（带柔和径向微光），象征「今日不断下降的新低点」。
     - **落盘接入**：用本机 `openpencil` 生成预览至 `/Users/danglei/Downloads/longown-icon-preview.png` 并肉眼确认后，写入 `Sources/LongownApp/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` + `Contents.json`，并在 `project.yml` 补全 `Assets.xcassets` 与 `ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon` 后通过 `ci.yml` 编译验证。

1. **前置：全自动配置 GitHub Actions Secrets（Agent 通过 `ego-browser` / `gh` 执行，用户仅登录）**
   - 目标仓库 `Rocktier/long-own` 仅需 4 项：`ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_PRIVATE_KEY`、`ASC_TEAM_ID`（Team ID 已知为 `7384875SK5`，Key ID / Issuer ID 同 Deeplog）。
   - Agent 自行检索本机或通过 `ego-browser` 登录 GitHub (`https://github.com/Rocktier/long-own/settings/secrets/actions`) 与 ASC API Keys 页面处理/写入 Secrets（仅在需要登录或 2FA 时 `handOff` 给用户）。

2. **签名与包体检**
   - `gh workflow run archive-check.yml --repo Rocktier/long-own`，确认主 App 与 `.appex` 的 provisioning profile 均包含 `group.com.rocktier.longown` 与 `iCloud.com.rocktier.longown`。

3. **正式出包上传**
   - `gh workflow run release.yml --repo Rocktier/long-own -f build_number=1`，核实 `ARCHIVE SUCCEEDED`、`EXPORT SUCCEEDED`、`prune_api_dev_certs.py` 正常。
   - `gh workflow run asc-status.yml --repo Rocktier/long-own`，确认 `build 1 | VALID | expired=False`。

4. **ASC 元数据、PPP 定价与提审（`ego-browser` 全权操作）**
   - 使用已落地的 `scripts/compose-store-screenshots.swift` 与 `48252401518` 真迹截图生成 10 张 6.9"（1320×2868）宣传图。
   - 通过 `ego-browser` 在 ASC 完成：配置 `com.rocktier.longown.pro` 东南亚 PPP 阶梯定价、填入 10 语商店文案（见 `docs/asc/`）、填写隐私政策 URL 与隐私问卷（无第三方追踪，仅本地 + iCloud）、上传 10 张 6.9" 宣传图、挂入 `build 1`（`AFTER_APPROVAL`）并提交审核。
   - 跑 `asc-status.yml` 二次核验 `1.0 | WAITING_FOR_REVIEW`，更新 `task_plan.md`、`progress.md` 与本文件 `Execution Receipt`。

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
