# HANDOFF · Longown Agent 协作与交接协议

> **角色与用法**：本文件是规划 Agent 与执行 Agent 之间的现役接口，保留当前基线、下一棒精确派发指令与从 Deeplog 继承的工程红线。
> **更新于**：2026-12-07 23:12（立项、v2 原型图与详细计划书已就绪，待 Phase 0 初始化工程）

---

## 1. Live Baseline（现役基线）

| 维度 | 当前事实 |
|---|---|
| 产品定位 | `Longown - Cost Per Day Tracker`（海外全区上架，**剔除中国大陆**；无账号纯本地 + iCloud 私有库 + 一次性买断 Pro） |
| 需求基线 | `Longown/PROJECT_BRIEF.md`、`Longown/task_plan.md`、`Longown/findings.md` |
| 视觉风格 | 借鉴同级目录 `Deeplog/Packages/DeeplogUI/Sources/DeeplogUI/DesignTokens.swift`（默认 `Blue Hour` `#0E1116` + `#9ED4F2`，浅色 `Sage` `#F5F2EB` + `#8CAD8C`） |
| 原型图（v2） | `/Users/danglei/Downloads/longown-prototype-v2/`（`01-items-home.png`、`02-add-sheet.png`、`03-item-detail.png`、`04-widgets.png` + `.fig`） |
| 代码与仓库 | 本地目录 `/Users/danglei/Documents/vibe coding/iOS/Longown`（尚未 `git init` / 未建远端 GitHub 仓库） |
| 本机环境边界 | 无 Xcode / iOS Simulator，仅可跑 SwiftPM（`swift build` / `swift run`）；iOS 构建与测试依赖 GitHub Actions（`macos-26`） |

---

## 2. Active Dispatch（下一棒指令 · Agent 直接执行）

### Dispatch 1 · Phase 0 工程骨架 + Phase 1 内核算法（当前主线）

按以下顺序推进，每步验证通过再进下一步：

1. **初始化工程目录与 Git**
   - 在 `/Users/danglei/Documents/vibe coding/iOS/Longown` 初始化 Git（`master` 分支）并配置 `.gitignore`（忽略 `.build/`、`*.xcodeproj`、`.DS_Store`、`DerivedData/`）。
   - 若用户尚未建远端仓库，先在本地完成 Phase 0+1 验证，需要跑 CI 时向用户确认 GitHub 仓库地址（预期 `Rocktier/longown`）。

2. **创建 SwiftPM 本地包骨架**
   - `Packages/LongownCore`（纯 Swift，声明 `.iOS(.v17), .macOS(.v14)`）：
     - `OwnedItem`、`ItemCategory`、`ItemStatus`（`active` / `retired` / `sold`）模型（`Codable`, `Sendable`, `Equatable`, `Identifiable`）。
     - `OwnershipEngine`：
       - 计算持有天数（按 `Calendar` 自然日，含购入当天至少 `1` 天；`retired`/`sold` 按 `endedAt` 封顶）。
       - 计算净成本（`sold` 为 `max(0, price - soldPrice)`）与日均成本（`netCost / Double(days)`）。
       - 计算汇总指标（`totalHeld`、`dailyBurn`、`avgDaysHeld`）。
       - 里程碑推算器（`MilestoneEngine`：判断已突破档位、计算到达下一目标如 `$1.00/d` / `$0.50/d` 还需天数）。
       - 保修倒计时计算（剩余天数、`expiringSoon` ≤ 30d、`expired`）。
     - `CoreTests` 可执行测试目标（覆盖全部边界：0 元物品、未来购入日容错、跨天/跨时区天数、`soldPrice >= price` 零净成本、里程碑精确天数）。
   - `Packages/LongownData`（纯 Swift + Foundation，声明 `.iOS(.v17), .macOS(.v14)`）：
     - `PlanLimits`（`free`: `maxActiveItems = 10`；`paid`: 无上限；`Retired`/`Sold` 不计入活跃上限）。
     - `ItemRepository` 协议与 `InMemoryItemRepository`。
     - `WidgetSnapshot`（传给 Widget Extension 的纯值快照）。
     - `CSVExporter` & `BackupCodec`（JSON 全量备份/合并恢复 + CSV 导出）。
     - `DataTests` 可执行测试目标。
   - `Packages/LongownUI`（SwiftUI，声明 `.iOS(.v17), .macOS(.v14)`）：
     - 从 `DeeplogUI/DesignTokens.swift` 移植并适配 `Theme`（至少先落地 `Blue Hour` 与 `Sage` 等 8 套完整主题）、`StatBlock`、`ProgressBar`、`CostRateText`（统一 `monospacedDigit()`）。

3. **配置 `project.yml` 与全套 GitHub Actions 骨架（借鉴 Deeplog）**
   - 参考 `Deeplog/project.yml` 编写 `Longown/project.yml`（XcodeGen 规范，Targets：`LongownApp`、`LongownWidget`、`LongownTests`、`LongownUITests`；Bundle ID 暂定 `com.rocktier.longown`）。
   - 直接复刻 `Deeplog/.github/workflows/`（`ci.yml`、`archive-check.yml`、`release.yml`、`asc-status.yml`）与 `Deeplog/scripts/`（`sync_localizations.py`、`prune_api_dev_certs.py`、`compose-store-screenshots.swift`），确保从第一天起具备与 Deeplog 同等的云端构建与发包能力。

4. **本机全量自检**
   - 运行 `swift run --package-path Packages/LongownCore CoreTests`
   - 运行 `swift run --package-path Packages/LongownData DataTests`
   - 运行 `swift build --package-path Packages/LongownUI`
   - 全部通过后更新 `task_plan.md`、`progress.md` 与本文件，再进入 **Phase 2（App 视图层编码）**。

---

## 3. Execution Receipt（执行 Agent 完成任务后必填）

```markdown
- Last Task: <任务描述>
- Head Commit: <commit hash>
- Verified Checks: <CoreTests / DataTests / LongownUI / CI run ID>
- Files Touched: <文件列表>
- Open Risks / Blockers: <阻塞项或待用户确认项>
```

---

## 4. Invariants & Hard Pitfalls（移植自 Deeplog 的不可破红线）

1. **SwiftData + CloudKit 硬规则**：所有 `@Model` 属性必须有默认值或为可选，严禁 `@Attribute(.unique)`；照片使用 `@Attribute(.externalStorage)` 压缩后存储，不可直接塞未压缩原图。
2. **StoreKit 2 真值规则**：`StoreManager` 必须通过 `EntitlementSource` 读取 `Transaction.currentEntitlements`，严禁写入本地 `UserDefaults` 解锁标记；XPC 拉取必须用非结构化硬超时（`TimeoutResumeGate`），不可用 `withTaskGroup`。
3. **Widget 与扩展隔离**：Widget Extension 不直接拉起沉重的 CloudKit 容器，主 App 每次变更物品状态后写 `WidgetSnapshot` 到 App Group `UserDefaults` 并触发 `WidgetCenter.shared.reloadAllTimelines()`。
4. **纯英文先行 + 多语言覆盖闸门**：所有 UI 英文文案需符合欧美 BIFL 习惯，进 `Resources/Localizable.xcstrings` 管理，绝不翻译 `accessibilityIdentifier` 与导出字段键名。
5. **无 Xcode 全托管发包红线（长期约束）**：本机没有 Xcode，禁止执行依赖本地 `xcodebuild` / `simctl` 的命令；iOS 编译、打包、签名、上传 ASC、状态查询全套流水线直接借鉴并复刻 `Deeplog/.github/workflows/`（`ci.yml`、`archive-check.yml`、`release.yml`、`asc-status.yml`）及 `Deeplog/scripts/prune_api_dev_certs.py`，在 GitHub Actions `macos-26` 上完成。
6. **分享即拉新红线（MVP 核心链路）**：分享海报系统（`ShareStudioView`）随 1.0 同步上线，必须精细打磨：支持多模板、一键隐私隐藏原价、3:4 / 9:16 切换、里程碑及退役结算时机触发，以高审美自然驱动社交传播。
7. **产品克制原则**：不出现消费焦虑文案、不推订阅制、不搞弹窗轰炸；把“越用越省、惜物长久”的正向反馈放在核心视觉层级。
