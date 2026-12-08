# HANDOFF · Longown Agent 协作与交接协议

> **角色与用法**：本文件是规划 Agent 与执行 Agent 之间的现役接口，保留当前基线、下一棒精确派发指令与从 Deeplog 继承的工程红线。
> **更新于**：2026-12-08（Phase 2–4 与 Phase 6 代码部分完成并通过本机全量自检；Phase 5 为 App Store Connect 非代码配置）

---

## 1. Live Baseline（现役基线）

| 维度 | 当前事实 |
|---|---|
| 产品定位 | `Longown - Cost Per Day Tracker`（海外全区上架，**剔除中国大陆**；无账号纯本地 + iCloud 私有库 + 一次性买断 Pro） |
| 需求基线 | `Longown/PROJECT_BRIEF.md`、`Longown/task_plan.md`、`Longown/findings.md` |
| 视觉风格 | 借鉴同级目录 `Deeplog/Packages/DeeplogUI/Sources/DeeplogUI/DesignTokens.swift`（默认 `Blue Hour` `#0E1116` + `#9ED4F2`，浅色 `Sage` `#F5F2EB` + `#8CAD8C`）；8 套完整主题已落入 `Packages/LongownUI/Sources/LongownUI/Theme.swift` |
| 原型图（v2） | `/Users/danglei/Downloads/longown-prototype-v2/`（`01-items-home.png`、`02-add-sheet.png`、`03-item-detail.png`、`04-widgets.png` + `.fig`），已核验存在 |
| 代码与仓库 | `/Users/danglei/Documents/vibe coding/iOS/Longown` 已 `git init`（`master`），HEAD `3e26c8d`；`origin` = `https://github.com/Rocktier/long-own.git`（已配置，**尚未推送**） |
| 本机环境边界 | Swift 6.1.2 / Command Line Tools，无完整 Xcode 与 Simulator；`swift build/run` 与 `xcodegen 2.46.0` 可用；iOS 构建与测试依赖 GitHub Actions（`macos-26`） |
| 本机验证状态 | `CoreTests` 47/47、`DataTests` 26/26（含 PDF 头自检）、`swift build --package-path Packages/LongownUI`、`xcodegen generate`、`sync_localizations.py --check`（10 语 / 105 词条）、Python/Shell 语法检查全部通过 |

---

## 2. Active Dispatch（下一棒指令 · Agent 直接执行）

### Dispatch 3 · Phase 5 App Store Connect 上架与 CI 真机验证（非代码主线）

代码层面已完成；剩余工作主要在 ASC 网页与 GitHub Actions：

1. **开发者门户与 ASC 配置**
   - 注册 Widget App ID `com.rocktier.longown.widget`（含 iCloud/CloudKit capability）、App Group `group.com.rocktier.longown`、iCloud 容器 `iCloud.com.rocktier.longown`。
   - ASC 建 App `Longown - Cost Per Day Tracker`，**销售区域剔除中国大陆**；创建一次性买断 IAP `com.rocktier.longown.pro`，配置 PPP 分区定价。
   - 将 ASC 生成的 IAP internalID 写入 `Configuration.storekit`（当前为占位 `"0"`），并补隐私政策 URL 与隐私清单。

2. **CI 验证（需先推送）**
   - 经用户确认后推送 `master` 到 `origin`；触发 `ci.yml`（`test-and-build` / `widget-compile` / `storekit-test`），`archive-check.yml` 校验 profile 断言，`release.yml` 上传 TestFlight。
   - 修复 CI 暴露的 iOS-only 编译问题（本机无 Xcode，SwiftData 实体与 App/Widget target 只能由 `macos-26` runner 编译）。

3. **产物验收**
   - 手动触发 `ci.yml` 的 screenshots job，逐张验收英文与多语言截图；`asc-status.yml` 只读核对版本 / 构建 / 内购状态。

4. **交接**
   - 通过后更新 `task_plan.md`、`progress.md` 与本文件。

---

## 3. Execution Receipt（执行 Agent 完成任务后必填）

- Last Task: Phase 2–4 与 Phase 6 代码层（App 视图、SwiftData、StoreKit 2、WidgetKit、10 语本地化、PDF 资产导出）
- Head Commit: `3e26c8d`
- Verified Checks: `CoreTests 47/47` / `DataTests 26/26` / `LongownUI swift build` / `xcodegen generate` / `sync_localizations.py --check`（10 语 105 词条）/ `py_compile` + `bash -n`
- Files Touched: `Package.swift`、`.gitignore`、`project.yml`、`Configuration.storekit`、`Packages/LongownCore/**`、`Packages/LongownData/**`、`Packages/LongownUI/**`、`Sources/{LongownApp,LongownShared,LongownWidget,LongownTests,LongownUITests}/**`、`Resources/Localizable.xcstrings`、`Localizations/en.lproj/Localizable.strings`、`.github/workflows/{ci,archive-check,release,asc-status}.yml`、`scripts/**`、`task_plan.md`
- Open Risks / Blockers:
  1. `origin` 已指向 `https://github.com/Rocktier/long-own.git` 但未推送；是否推送需用户确认。
  2. Developer Portal 尚未注册 `com.rocktier.longown.widget` App ID、App Group `group.com.rocktier.longown`、iCloud 容器 `iCloud.com.rocktier.longown`；未注册前 `archive-check.yml` 的 profile 断言必失败。
  3. `Configuration.storekit` 的 `internalID` 为占位 `"0"`，需 ASC 建 IAP 后替换为真实 ID；产品 ID 已定为 `com.rocktier.longown.pro`。
  4. `Sources/LongownTests/**` 与 `Sources/LongownUITests/**` 目前是占位测试，Phase 3/4 必须替换为真实 StoreKit 与截图走查实现，否则 CI 产物为空。
  5. iOS target（App/Widget/SwiftData 实体）无法在本机编译，须由 GitHub Actions `macos-26` runner 验证；`asc-status.yml` 需在 ASC 建 App 后才能返回有效数据。

---

## 4. Invariants & Hard Pitfalls（移植自 Deeplog 的不可破红线）

1. **SwiftData + CloudKit 硬规则**：所有 `@Model` 属性必须有默认值或为可选，严禁 `@Attribute(.unique)`；照片使用 `@Attribute(.externalStorage)` 压缩后存储，不可直接塞未压缩原图。
2. **StoreKit 2 真值规则**：`StoreManager` 必须通过 `EntitlementSource` 读取 `Transaction.currentEntitlements`，严禁写入本地 `UserDefaults` 解锁标记；XPC 拉取必须用非结构化硬超时（`TimeoutResumeGate`），不可用 `withTaskGroup`。
3. **Widget 与扩展隔离**：Widget Extension 不直接拉起沉重的 CloudKit 容器，主 App 每次变更物品状态后写 `WidgetSnapshot` 到 App Group `UserDefaults` 并触发 `WidgetCenter.shared.reloadAllTimelines()`。
4. **纯英文先行 + 多语言覆盖闸门**：所有 UI 英文文案需符合欧美 BIFL 习惯，进 `Resources/Localizable.xcstrings` 管理，绝不翻译 `accessibilityIdentifier` 与导出字段键名。
5. **无 Xcode 全托管发包红线（长期约束）**：本机没有 Xcode，禁止执行依赖本地 `xcodebuild` / `simctl` 的命令；iOS 编译、打包、签名、上传 ASC、状态查询全套流水线直接借鉴并复刻 `Deeplog/.github/workflows/`（`ci.yml`、`archive-check.yml`、`release.yml`、`asc-status.yml`）及 `Deeplog/scripts/prune_api_dev_certs.py`，在 GitHub Actions `macos-26` 上完成。
6. **分享即拉新红线（MVP 核心链路）**：分享海报系统（`ShareStudioView`）随 1.0 同步上线，必须精细打磨：支持多模板、一键隐私隐藏原价、3:4 / 9:16 切换、里程碑及退役结算时机触发，以高审美自然驱动社交传播。
7. **产品克制原则**：不出现消费焦虑文案、不推订阅制、不搞弹窗轰炸；把“越用越省、惜物长久”的正向反馈放在核心视觉层级。
