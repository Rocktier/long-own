# HANDOFF · Longown Agent 协作与交接协议

> **角色与用法**：本文件是规划 Agent 与执行 Agent 之间的现役接口，保留当前基线、下一棒精确派发指令与从 Deeplog 继承的工程红线。
> **更新于**：2026-12-08（Phase 2–4 与 Phase 6 代码完成；已推送远端、Portal/ASC 建档完成，CI 首轮编译问题修复中）

---

## 1. Live Baseline（现役基线）

| 维度 | 当前事实 |
|---|---|
| 产品定位 | `Longown - Cost Per Day Tracker`（海外全区上架，**剔除中国大陆**；无账号纯本地 + iCloud 私有库 + 一次性买断 Pro） |
| 需求基线 | `Longown/PROJECT_BRIEF.md`、`Longown/task_plan.md`、`Longown/findings.md` |
| 视觉风格 | 借鉴同级目录 `Deeplog/Packages/DeeplogUI/Sources/DeeplogUI/DesignTokens.swift`（默认 `Blue Hour` `#0E1116` + `#9ED4F2`，浅色 `Sage` `#F5F2EB` + `#8CAD8C`）；8 套完整主题已落入 `Packages/LongownUI/Sources/LongownUI/Theme.swift` |
| 原型图（v2） | `/Users/danglei/Downloads/longown-prototype-v2/`（`01-items-home.png`、`02-add-sheet.png`、`03-item-detail.png`、`04-widgets.png` + `.fig`），已核验存在 |
| 代码与仓库 | `/Users/danglei/Documents/vibe coding/iOS/Longown`；`origin` = `https://github.com/Rocktier/long-own.git`（**public**，已推送）。仓库不含任何凭证；`ASC_*` secrets 由用户在网页侧配置 |
| 本机环境边界 | Swift 6.1.2 / Command Line Tools，无完整 Xcode 与 Simulator；`swift build/run` 与 `xcodegen 2.46.0` 可用；iOS 构建与测试依赖 GitHub Actions（`macos-26`） |
| 本机验证状态 | `CoreTests` 47/47、`DataTests` 26/26（含 PDF 头自检）、`swift build --package-path Packages/LongownUI`、`xcodegen generate`、`sync_localizations.py --check`（10 语 / 105 词条）、Python/Shell 语法检查全部通过 |
| Portal / ASC 状态 | 已注册 `com.rocktier.longown`、`com.rocktier.longown.widget`、`group.com.rocktier.longown`、`iCloud.com.rocktier.longown`，双 App ID 均已关联 App Group + CloudKit 并 Confirm；ASC App ID `6844368558`（174 国，剔除中国大陆）；IAP `com.rocktier.longown.pro` Apple ID `6844371362`、基准价 $6.99，已回填 `Configuration.storekit` |

---

## 2. Active Dispatch（下一棒指令 · Agent 直接执行）

### Dispatch 3 · Phase 5 推送云端首验 + Portal/ASC 建档 + 上架收口

> 代码层（Phase 0–4 + Phase 6）已完成。接下来按 **A（GitHub 首轮编译）→ B（Portal & ASC 建档）→ C（打包与提审）** 依次推进，每步留证再进下一步：

#### A. 推送远端、补全 UI 测试与首轮云端 CI（先跑通代码编译）
1. **核实 GitHub Secrets 与推送**
   - 推送 `master` 至 `origin`（`https://github.com/Rocktier/long-own.git`）：若本机代理 `git push` 遇 502，参考 Deeplog 经验用 Git Data API 推送（保留 `scripts/*.sh`/`*.py` 权限位）。
   - 在 GitHub Repo `Settings -> Secrets and variables -> Actions` 核实/配置与 Deeplog 同源的签发 Secrets（`ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_PRIVATE_KEY`、`ASC_TEAM_ID`、`P12_BASE64`/`P12_PASSWORD` 等，以 `.github/workflows/*.yml` 引用为准）。
2. **修复首轮 iOS-only 编译问题**
   - 推送后自动触发 `ci.yml`（`test-and-build`、`widget-compile`、`storekit-test`）。
   - 重点排查 `Sources/LongownShared`（SwiftData `@Model` 实体、`Persistence`）与 `LongownApp` / `LongownWidget` 在 `macos-26` + Xcode 下的首次真编译报错并修绿。
3. **替换 `Sources/LongownUITests` 占位测试**
   - 当前 `LongownScreenshotUITests.swift`、`PaywallTapUITests.swift`、`LargeTextLayoutUITests.swift`、`SimulatorCoverageUITests.swift` 仅 ~190B 占位。
   - 补齐真实 XCUITest：遍历 `Items` 首页、`AddItemSheet` 录入、`ItemDetailView`、`ShareStudioView`（含隐藏原价切换）、`InsightsView`、`PaywallView` 点击反馈，并输出 6.9"（1320×2868）截图 artifact。

#### B. Developer Portal 与 App Store Connect 建档（使用 `ego-browser`）
> 登录态过期或遇 2FA 时立刻 `task.handOff()` 交用户完成，绝不硬绕；操作完成后 `await task.finish({ keep: [] })`。
1. **Developer Portal 能力开通（Certificates, Identifiers & Profiles）**
   - 注册主 App ID：`com.rocktier.longown`；注册扩展 App ID：`com.rocktier.longown.widget`。
   - 新建 App Group：`group.com.rocktier.longown`；新建 iCloud 容器：`iCloud.com.rocktier.longown`。
   - **双端勾选**：为 `com.rocktier.longown` 与 `com.rocktier.longown.widget` 同时勾选 `App Groups`（关联 `group.com.rocktier.longown`）与 `iCloud`（勾选 `Include CloudKit support`，关联 `iCloud.com.rocktier.longown`）；点 `Save` 后务必点二次 **`Confirm`** 弹出框。
   - 为 `com.rocktier.longown` 确认勾选 `In-App Purchase`。
2. **App Store Connect 建 App 与内购商品**
   - 新建 iOS App：名称 **`Longown - Cost Per Day Tracker`**，Bundle ID 选 `com.rocktier.longown`，SKU `com.rocktier.longown`。
   - **Pricing and Availability**：销售地区选全球 **174/175 区（务必手动剔除中国大陆 Mainland China）**。
   - **In-App Purchases**：新建 Non-Consumable 一次性买断商品 `com.rocktier.longown.pro`（Reference Name: `Longown Pro`），设基准价（如 `$6.99` / `$9.99`）并配置 **东南亚等发展中市场 PPP 购买力平价阶梯定价**；填写审核截图与说明后保存。
   - **回填 `Configuration.storekit`**：从 ASC 取得 IAP 的真实 `internalID` 替换项目根目录 `Configuration.storekit` 中的占位 `"0"`，提交并跑绿 `storekit-test` 与 `storekit-live`。

#### C. 签名体检、打包上传与提审验收
1. **签名与包体检**：运行 `gh workflow run archive-check.yml`，确认主 App 与 `.appex` provisioning profile 均包含 `group.com.rocktier.longown` 与 `iCloud.com.rocktier.longown`。
2. **正式出包上传**：运行 `gh workflow run release.yml -f build_number=1`，核实 `ARCHIVE SUCCEEDED`、`EXPORT SUCCEEDED`、`prune_api_dev_certs.py` 正常；跑 `gh workflow run asc-status.yml` 确认 `build 1 | VALID | expired=False`。
3. **ASC 元数据与宣传图提审**：
   - 运行 `gh workflow run ci.yml`（`workflow_dispatch`）跑通 `screenshots`（含 10 语抽查与 `ar` RTL 布局走查）与 `storekit-live`；用 `scripts/compose-store-screenshots.swift` 生成 10 张 6.9"（1320×2868）暖纸白撞色宣传图。
   - ASC 填写 10 语商店文案（突出 Cost Per Day / 隐私无账号 / 一次性买断 / 分享海报）、隐私政策 URL、App 隐私问卷（声明无第三方追踪，数据仅存本地与 iCloud），挂入 `build 1`，选 `AFTER_APPROVAL` 提交审核。
   - `asc-status.yml` 二次核验 `1.0 | WAITING_FOR_REVIEW`，更新 `task_plan.md`、`progress.md` 与本文件 `Execution Receipt`。

---

## 3. Execution Receipt（执行 Agent 完成任务后必填）

- Last Task: Phase 2–4 与 Phase 6 代码层（App 视图、SwiftData、StoreKit 2、WidgetKit、10 语本地化、PDF 资产导出）
- Head Commit: `abf3673`
- Verified Checks: `CoreTests 47/47` / `DataTests 26/26` / `LongownUI swift build` / `xcodegen generate` / `sync_localizations.py --check`（10 语 105 词条）/ `py_compile` + `bash -n`
- Files Touched: `Package.swift`、`.gitignore`、`project.yml`、`Configuration.storekit`、`Packages/LongownCore/**`、`Packages/LongownData/**`、`Packages/LongownUI/**`、`Sources/{LongownApp,LongownShared,LongownWidget,LongownTests,LongownUITests}/**`、`Resources/Localizable.xcstrings`、`Localizations/en.lproj/Localizable.strings`、`.github/workflows/{ci,archive-check,release,asc-status}.yml`、`scripts/**`、`task_plan.md`
- Open Risks / Blockers:
  1. 远端仓库为 public：不得提交任何私钥、p8/p12、ASC 凭证或真实 secret；当前仓库仅含代码与占位/公开配置。
  2. GitHub Actions `ASC_*` secrets 仍由用户在网页侧配置，未落盘；未配置前 `archive-check` / `release` / `asc-status` 不可用。
  3. CI 首轮 iOS 编译暴露的跨 SDK 与 Swift 6 问题正逐轮修复（已修 `NSValue`、`ISO8601DateFormatter`、`@Bindable`、`@MainActor`）；需等 `ci.yml` 全绿。
  4. 本机 git 与远端曾因网络故障改用 Git Data API 推送，本地 HEAD 与远端 SHA 可能不一致；网络恢复后需 `git fetch origin && git reset --hard origin/master` 同步。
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
