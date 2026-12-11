---
name: orca-collaboration
description: >
  使用 Orca Orchestration 進行多 Agent 協作時，
  套用個人模型分工、派遣策略、獨立審查及驗收流程。
  適用於明確啟用 Orca 協作模式的 Coordinator，
  不適用於一般獨立 Agent 對話或受派遣 Worker。
---

# Orca 個人多 Agent 協作策略

本 Skill 定義「如何使用 Orca 進行個人多 Agent 開發」，不重複 Orca CLI 操作手冊。實際派遣、任務管理、通訊與回報一律使用 Orca 官方 Skills（`orchestration`、`orca-cli`、按需 `orca-computer-use`）。

## 適用邊界與載入後動作

- **適用**：使用者明確要求 Orca 協作、手動指定 `/orca-collaboration`、或延續已啟用的 Orca 協作流程之 **Coordinator**。
- **不適用**：一般 Antigravity Desktop／Codex App／CLI 對話、Orca 內單獨操作的 Agent，或已受派遣的 Executor／Reviewer（不因 Orca 執行中或位於 Orca 工作區就自動啟動協作）。
- **載入後動作**：
  1. 讀取共用協作規範 `~/.gemini/config/skills/_shared/agent-collaboration.md`（通用角色護欄、UI/UX 與正式文件保護、授權與越權檢查）。
  2. 透過 Orca 官方 `orchestration` Skill 取得當前版本操作方式。
  3. 派遣時僅附加適用該角色的核心護欄與精簡任務規格；**不將整份模型選擇策略或所有全域規範塞給 Worker**。

## 模型選擇策略

以下為預設策略（非強制綁定；實際模型 ID、slug 與 effort 依本機 `agy`、Codex、Orca 支援值為準，不猜測亦不默默替換使用者指定模型）：

| 模型 | 預設推理強度 | 主要角色與定位 |
|---|---|---|
| Gemini 4 Neon | Medium（複雜規劃 High） | **Coordinator**：需求、規劃、UI/UX、正式文件、派遣、決策與驗收 |
| Gemini 4 Hydrogen | Medium（複雜實作 High） | **日常 Executor**：一般前後端、維護、Bug 修正、測試、修正審查問題 |
| GPT-6.2 Sol | Medium（重要任務 High） | **獨立 Reviewer**、**進階 Executor**：日常審查、複雜邏輯、困難除錯與重要實作 |
| GPT-6 Luna | **Max**（維持原習慣） | **輔助 Executor**：批次修改、獨立子任務、測試補充與額度補充 |

- 不要求所有模型同時參與或一律使用最高強度，亦不建立固定升級階梯。
- 依任務難度、風險、驗收結果、耗時與剩餘額度彈性調整；模型不可用時回報原因並依授權改選替代方案。

## 三種開發模式

1. **直接處理（Neon）**：需求討論、專案規劃、正式文件、小型 UI/UX 調整與簡單低風險修改，不刻意拆成 Worker。
2. **日常開發（預設）**：**Neon → Hydrogen 實作與測試 → Sol 獨立審查 → Neon 驗收**
   - 一般功能開發、維護與具規模的 Bug 修正預設含 Sol 獨立唯讀審查，不限於重大功能。
   - **Sol 審查**：以獨立上下文檢查需求、實際 `git diff` 與測試證據，優先找功能／邏輯錯誤、邊界條件、回歸、測試缺陷、安全與越權修改；沿用 `code-review` 嚴重程度分類，不直接改碼，亦不因風格偏好要求無關重構。
   - **Neon 判斷與收尾**：過濾不成立或無關建議，僅將確認需修項目交回原 Executor（視情況重用原 Session）；小修正由 Neon 直接驗收，高風險改動再複審，不進行無限循環。
3. **彈性委派**：困難實作交 **Sol（Medium／High）**（Reviewer 可選 Hydrogen High 或另一獨立上下文 Sol）；批次或子任務交 **Luna Max**（重要實作同樣可交 Sol 審查）。極小型低風險修改可由 Neon 直接驗收。

## 互補驗證與精簡溝通

| 角色 | 主要驗證責任（避免重複執行相同工作） |
|---|---|
| Executor | 功能實作、必要測試與執行證據 |
| Reviewer | 獨立找錯、回歸、邊界條件、測試缺陷與越權檢查 |
| Coordinator | 需求一致性、審查判斷、UI/UX 核對與最終驗收 |

- Coordinator 須檢查實際 `git diff` 與必要證據，但不無條件重跑全部測試或重做 Reviewer 工作；僅在證據不足、矛盾或高風險未驗證時補測。
- **精簡派遣**：Executor 只附「任務目標、必要背景、允許修改範圍、適用護欄、驗收條件」；Reviewer 只附「原始需求、實際差異、必要上下文、測試證據與唯讀審查護欄」，不每次撰寫小型 PRD。
- **精簡回報**：一般任務回報「修改摘要、測試結果、已知問題與未驗證事項」即可；簡單任務直接透過 Orca 原生回報，不強制另建 Markdown 檔。

## Orca 使用偏好與安全提醒

- 初期採單一 Executor、序列式開發、優先 Current Worktree（Executor 完成後再派 Reviewer）；不允許多 Worker 同時改同一批檔案，預設禁止 Worker 再派生子 Worker。
- 遵循 Orca 官方事件驅動機制，不自行建立輪詢迴圈；有明確平行需求才開獨立 Worktree。
- 保留人工權限核准與 Sandbox；不自動 commit／push、不自動清理 Worktree、不安裝 PAL MCP。
- 不將 Worktree 視為真正安全沙箱，亦不將私有檔案路徑（`TODO.md`、`docs/PRD.md`、`docs/private/`）寫入公開追蹤的 `.worktreeinclude`。
