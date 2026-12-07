# HANDOFF · Longown Agent 协作与交接协议

> **角色与用法**：本文件是规划 Agent 与执行 Agent 之间的现役接口，保留当前基线、下一棒精确派发指令与从 Deeplog 继承的工程红线。
> **更新于**：2026-12-08（Phase 0 骨架与 Phase 1 内核已完成并通过本机全量自检，待 Phase 2 App 视图层编码）

---

## 1. Live Baseline（现役基线）

| 维度 | 当前事实 |
|---|---|
| 产品定位 | `Longown - Cost Per Day Tracker`（海外全区上架，**剔除中国大陆**；无账号纯本地 + iCloud 私有库 + 一次性买断 Pro） |
| 需求基线 | `Longown/PROJECT_BRIEF.md`、`Longown/task_plan.md`、`Longown/findings.md` |
| 视觉风格 | 借鉴同级目录 `Deeplog/Packages/DeeplogUI/Sources/DeeplogUI/DesignTokens.swift`（默认 `Blue Hour` `#0E1116` + `#9ED4F2`，浅色 `Sage` `#F5F2EB` + `#8CAD8C`）；8 套完整主题已落入 `Packages/LongownUI/Sources/LongownUI/Theme.swift` |
| 原型图（v2） | `/Users/danglei/Downloads/longown-prototype-v2/`（`01-items-home.png`、`02-add-sheet.png`、`03-item-detail.png`、`04-widgets.png` + `.fig`），已核验存在 |
| 代码与仓库 | `/Users/danglei/Documents/vibe coding/iOS/Longown` 已 `git init`（`master`），HEAD `b24ff2a`；`origin` = `https://github.com/Rocktier/long-own.git`（已配置，**尚未推送**） |
| 本机环境边界 | Swift 6.1.2 / Command Line Tools，无完整 Xcode 与 Simulator；`swift build/run` 与 `xcodegen 2.46.0` 可用；iOS 构建与测试依赖 GitHub Actions（`macos-26`） |
| 本机验证状态 | `CoreTests` 47/47、`DataTests` 25/25、`swift build --package-path Packages/LongownUI`、`xcodegen generate`、`sync_localizations.py --check`、Python/Shell 语法检查全部通过 |

---

## 2. Active Dispatch（下一棒指令 · Agent 直接执行）

### Dispatch 2 · Phase 2 App 视图层编码（当前主线）

按以下顺序推进，每步验证通过再进下一步：

1. **接通设计系统与主入口**
   - 在 `Sources/LongownApp/LongownApp.swift` 注入 `.environment(\.theme, ...)`，主题选择持久化走 `UserDefaults` 存储 key（只存 `Theme.id`，读取用 `Theme.resolved` 容错）。
   - 用 `LongownUI` 的 `StatBlock`、`ProgressBar`、`CostRateText` 作为唯一数字/进度出口；所有金额与天数保持 `.monospacedDigit()`。

2. **对照 v2 原型图实现核心视图**（文件落在 `Sources/LongownApp/`，自行拆分子目录）
   - `ItemsView`：顶部 `Daily Burn` 汇总卡 + `Active / Archived` 分段 + 物品卡片（缩略图/首字母徽标、名称、持有天数、大字日均成本）。
   - `AddEditItemSheet`：`PhotosPicker` 拍照/选图 → 名称 → 价格 → 购买日期（默认今天）→ 分类胶囊 → 可选保修到期日 → 底部实时预览起始日均；落库前调用 `PlanLimits.free.canAddItem(activeCount:)` 卡点。
   - `ItemDetailView`：大图/徽标卡、`CostRateText`、持有天数与总投入、`MilestoneEngine.progress` 进度条、保修倒计时、`Mark as Retired` / `Mark as Sold` 流转面板，以及里程碑/结清瞬间的「Preview Share Card」温和入口。
   - `ShareStudioView`（MVP 1.0 核心获客引擎）：三套模板（单品海报 / 里程碑阶梯小票卡 / Top 3 总览）、一键隐藏原价、3:4 与 9:16 切换、克制 `Longown · Cost Per Day` 角标；动画受 `AmbientMotion.isUITesting` 守卫。
   - `InsightsView`、`SettingsView`、`PaywallView`：按 `task_plan.md` Phase 2 清单落地；付费墙无倒计时、无焦虑营销。

3. **接通 Widget 快照链路（为 Phase 3 打底）**
   - 主 App 每次物品状态变更后，用 `LongownData.WidgetSnapshot` 写 App Group `group.com.rocktier.longown` 的 `UserDefaults`，并触发 `WidgetCenter.shared.reloadAllTimelines()`。
   - `Sources/LongownWidget/` 的占位实现替换为读取该快照渲染；保持 `LongownUI` 主题一致，不直接构建 CloudKit 容器。

4. **验证与交接**
   - 本机只跑纯 Swift 检查：`swift run --package-path Packages/LongownCore CoreTests`、`swift run --package-path Packages/LongownData DataTests`、`swift build --package-path Packages/LongownUI`、`xcodegen generate --spec project.yml`。
   - iOS 编译、UI 走查、截图产物全部交由 GitHub Actions；本机禁止 `xcodebuild` / `simctl`。
   - 通过后更新 `task_plan.md`、`progress.md` 与本文件，再进入 **Phase 3（持久化、StoreKit 2 与 WidgetKit）**。

---

## 3. Execution Receipt（执行 Agent 完成任务后必填）

- Last Task: Phase 0 工程骨架 + Phase 1 `LongownCore` / `LongownData` / `LongownUI` 领域内核
- Head Commit: `b24ff2a`
- Verified Checks: `CoreTests 47/47` / `DataTests 25/25` / `LongownUI swift build` / `xcodegen generate` / `sync_localizations.py --check` / `py_compile` + `bash -n` / `git status clean`
- Files Touched: `Package.swift`、`.gitignore`、`project.yml`、`Configuration.storekit`、`Packages/LongownCore/**`、`Packages/LongownData/**`、`Packages/LongownUI/**`、`Sources/{LongownApp,LongownShared,LongownWidget,LongownTests,LongownUITests}/**`、`Resources/Localizable.xcstrings`、`Localizations/en.lproj/Localizable.strings`、`.github/workflows/{ci,archive-check,release,asc-status}.yml`、`scripts/**`、`task_plan.md`
- Open Risks / Blockers:
  1. `origin` 已指向 `https://github.com/Rocktier/long-own.git` 但未推送；是否推送需用户确认。
  2. Developer Portal 尚未注册 `com.rocktier.longown.widget` App ID、App Group `group.com.rocktier.longown`、iCloud 容器 `iCloud.com.rocktier.longown`；未注册前 `archive-check.yml` 的 profile 断言必失败。
  3. `Configuration.storekit` 的 `internalID` 为占位 `"0"`，需 ASC 建 IAP 后替换为真实 ID；产品 ID 已定为 `com.rocktier.longown.pro`。
  4. `Sources/LongownTests/**` 与 `Sources/LongownUITests/**` 目前是占位测试，Phase 3/4 必须替换为真实 StoreKit 与截图走查实现，否则 CI 产物为空。
  5. CI 中 Deeplog 专用的一次性运维 `asc-fix.yml` / `asc-release.yml` 已删除；`asc-status.yml` 需在 ASC 建 App 后才能返回有效数据。

---

## 4. Invariants & Hard Pitfalls（移植自 Deeplog 的不可破红线）

1. **SwiftData + CloudKit 硬规则**：所有 `@Model` 属性必须有默认值或为可选，严禁 `@Attribute(.unique)`；照片使用 `@Attribute(.externalStorage)` 压缩后存储，不可直接塞未压缩原图。
2. **StoreKit 2 真值规则**：`StoreManager` 必须通过 `EntitlementSource` 读取 `Transaction.currentEntitlements`，严禁写入本地 `UserDefaults` 解锁标记；XPC 拉取必须用非结构化硬超时（`TimeoutResumeGate`），不可用 `withTaskGroup`。
3. **Widget 与扩展隔离**：Widget Extension 不直接拉起沉重的 CloudKit 容器，主 App 每次变更物品状态后写 `WidgetSnapshot` 到 App Group `UserDefaults` 并触发 `WidgetCenter.shared.reloadAllTimelines()`。
4. **纯英文先行 + 多语言覆盖闸门**：所有 UI 英文文案需符合欧美 BIFL 习惯，进 `Resources/Localizable.xcstrings` 管理，绝不翻译 `accessibilityIdentifier` 与导出字段键名。
5. **无 Xcode 全托管发包红线（长期约束）**：本机没有 Xcode，禁止执行依赖本地 `xcodebuild` / `simctl` 的命令；iOS 编译、打包、签名、上传 ASC、状态查询全套流水线直接借鉴并复刻 `Deeplog/.github/workflows/`（`ci.yml`、`archive-check.yml`、`release.yml`、`asc-status.yml`）及 `Deeplog/scripts/prune_api_dev_certs.py`，在 GitHub Actions `macos-26` 上完成。
6. **分享即拉新红线（MVP 核心链路）**：分享海报系统（`ShareStudioView`）随 1.0 同步上线，必须精细打磨：支持多模板、一键隐私隐藏原价、3:4 / 9:16 切换、里程碑及退役结算时机触发，以高审美自然驱动社交传播。
7. **产品克制原则**：不出现消费焦虑文案、不推订阅制、不搞弹窗轰炸；把“越用越省、惜物长久”的正向反馈放在核心视觉层级。
