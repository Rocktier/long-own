# HANDOFF · Longown Agent 协作与交接协议

> **角色与用法**：本文件是规划 Agent 与执行 Agent 之间的现役接口，保留当前基线、下一棒精确派发指令与从 Deeplog 继承的工程红线。
> **更新于**：2026-12-08（代码层完成；已推送远端、Portal/ASC 建档完成；`ci.yml` 三个必跑 job 全绿，待 secrets 配置后进打包提审）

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
| 云端 CI 状态 | `ci.yml` run `48001416759` **success**：`test-and-build` ✓ / `storekit-test` ✓ / `widget-compile` ✓；`screenshots` 与 `storekit-live` 为手动 job，尚未触发 |

---

## 2. Active Dispatch（下一棒指令 · Agent 直接执行）

### Dispatch 4 · Phase 5 签名体检、打包上传与提审（代码与 CI 已就绪）

> A（推送与首轮 CI）与 B（Portal/ASC 建档）均已完成。剩余为云端发包与 ASC 元数据，按 **1 → 4** 推进：

1. **前置：配置 GitHub Actions Secrets（用户负责）**
   - 在 `https://github.com/Rocktier/long-own/settings/secrets/actions` 配置 `ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_PRIVATE_KEY`、`ASC_TEAM_ID`，以及 workflow 引用的 P12 相关 secret。
   - 当前 `gh secret list` 为空；未配置前 `archive-check.yml` / `release.yml` / `asc-status.yml` 不可运行。

2. **签名与包体检**
   - `gh workflow run archive-check.yml --repo Rocktier/long-own`，确认主 App 与 `.appex` 的 provisioning profile 均包含 `group.com.rocktier.longown` 与 `iCloud.com.rocktier.longown`。

3. **正式出包上传**
   - `gh workflow run release.yml --repo Rocktier/long-own -f build_number=1`，核实 `ARCHIVE SUCCEEDED`、`EXPORT SUCCEEDED`、`prune_api_dev_certs.py` 正常。
   - `gh workflow run asc-status.yml --repo Rocktier/long-own`，确认 `build 1 | VALID | expired=False`。

4. **ASC 元数据与提审**
   - 手动触发 `gh workflow run ci.yml --repo Rocktier/long-own`（`workflow_dispatch`）跑 `screenshots`（10 语与 `ar` RTL 走查）与 `storekit-live`；逐张验收截图。
   - 用 `scripts/compose-store-screenshots.swift` 生成 10 张 6.9"（1320×2868）宣传图（该脚本尚未移植到 Longown，需按 Deeplog 版本改写文案）。
   - ASC 填 10 语商店文案（Cost Per Day / 隐私无账号 / 一次性买断 / 分享海报）、隐私政策 URL、App 隐私问卷（无第三方追踪，数据仅本地 + iCloud）；挂 `build 1`，选 `AFTER_APPROVAL` 提交。
   - `asc-status.yml` 二次核验 `1.0 | WAITING_FOR_REVIEW`，更新 `task_plan.md`、`progress.md` 与本文件 `Execution Receipt`。

---

## 3. Execution Receipt（执行 Agent 完成任务后必填）

- Last Task: 推送远端、Portal/ASC 建档、XCUITest 补全与 CI 修绿（跨 SDK / Swift 6 / 测试定位）
- Head Commit: `33284f4`（远端 `master`；本机因网络故障曾用 Git Data API 直推，SHA 同步待网络恢复）
- Verified Checks: 本机 `CoreTests 47/47` / `DataTests 26/26` / `LongownUI swift build` / `xcodegen generate` / `sync_localizations.py --check`（10 语 105 词条）；云端 `ci.yml` run `48001416759` success（`test-and-build` / `storekit-test` / `widget-compile` 全绿）
- Files Touched: `Package.swift`、`.gitignore`、`project.yml`、`Configuration.storekit`、`Packages/LongownCore/**`、`Packages/LongownData/**`、`Packages/LongownUI/**`、`Sources/{LongownApp,LongownShared,LongownWidget,LongownTests,LongownUITests}/**`、`Resources/Localizable.xcstrings`、`Localizations/en.lproj/Localizable.strings`、`.github/workflows/{ci,archive-check,release,asc-status}.yml`、`scripts/**`、`task_plan.md`
- Open Risks / Blockers:
  1. 远端仓库为 public：不得提交任何私钥、p8/p12、ASC 凭证或真实 secret；当前仓库仅含代码与占位/公开配置。
  2. GitHub Actions `ASC_*` secrets 仍由用户在网页侧配置，未落盘；未配置前 `archive-check` / `release` / `asc-status` 不可用。
  3. `ci.yml` 三个必跑 job 已全绿；`screenshots` / `storekit-live` 仅手动触发，尚未验收。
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
