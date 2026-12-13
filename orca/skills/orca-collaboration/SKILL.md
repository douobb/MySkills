---
name: orca-collaboration
description: >
  使用 Orca Orchestration 進行角色導向多 Agent 協作時，
  套用跨平台 Coordinator 協作流程、任務導向模型推薦、可覆蓋模型偏好、實作前確認、獨立審查及驗收流程。
  在 Orca 啟動且不具 Worker preamble 的主 Agent（Antigravity 或 Codex）對話中預設適用，
  亦支援手動 `/orca-collaboration` 啟用；不適用於獨立 Antigravity／Codex 對話或受派遣 Worker。
---

# Orca 角色導向多 Agent 協作策略

本 Skill 定義「如何以角色導向方式使用 Orca 進行多 Agent 協作」，適用於擔任 Coordinator 的 Antigravity 或 Codex 主 Agent，不重複 Orca CLI 操作手冊。實際派遣、任務管理、通訊與回報一律使用 Orca 官方 Skills（`orchestration`、`orca-cli`、按需 `orca-computer-use`）。

## 1. 適用邊界與載入後動作

- **適用**：由 Orca 啟動且不具 Worker preamble（Task／Dispatch ID）的主 Agent（偵測到 `ORCA_CLI_COMMAND` 或 `ORCA_TERMINAL_HANDLE`）預設啟用；亦保留手動 `/orca-collaboration`、明確要求 Orca 協作或延續既有 Orca 協作流程作為明確入口。
- **不適用**：獨立 Antigravity Desktop／CLI、獨立 Codex App／CLI，或帶有 Task／Dispatch ID preamble 的受派遣 Worker（不得自行啟動新的協作流程）。
- **載入後動作**：
  1. 讀取共用協作規範（Antigravity：`~/.gemini/config/skills/_shared/agent-collaboration.md`；Codex：`~/.codex/references/agent-collaboration.md`）。
  2. 讀取 [references/model-preferences.md](references/model-preferences.md) 取得個人模型定位、複雜度與額度原則參考。
  3. 透過 Orca 官方 `orchestration` Skill 取得當前版本操作方式（Codex 擔任 Orca Coordinator 時，Worker 派遣統一走 Orca Orchestration，不混用 Codex 內部原生 Subagent）。
  4. 派遣時僅附加適用該角色的核心護欄與精簡任務規格；**不將整份模型偏好或所有全域規範塞給 Worker**。
  5. 若缺少必要 Skill、派遣不可用或受阻，須如實回報原因與可行處理方式，不得宣稱已啟用協作卻未派遣，亦不得未經確認默默改由主 Agent 完成全部工作。

## 2. 模型選擇優先順序與任務導向推薦

### 優先順序（區分單次指定與持續偏好）
1. **使用者本次任務明確指定的模型與角色**（僅在明顯不適合、不可用或高風險時補說明／替代建議）。
2. **目前任務已確認的模型分工**。
3. **專案或對話中持續適用的模型偏好**（若不適合新任務，可說明原因並提替代方案，不得未經確認自行更換）。
4. **依實際任務特性結合 [references/model-preferences.md](references/model-preferences.md) 的一般個人預設偏好主動推薦**；模型不可用、額度不足或無法以指定強度啟動時，如實回報並提替代方案。

### 任務導向推薦原則（自然語言判斷，不建評分矩陣或 Router）
- 先前某次任務的模型選擇不自動成為後續所有任務的固定配置；新任務仍須依實際需求與專案現況綜合考量：任務類型、實作範圍與複雜度、跨模組影響、核心邏輯／資料格式／架構變動、需求明確度、失敗與回歸風險、模型定位、推理強度與成本、可用模型與已知額度（**無額度資訊時不推測剩餘額度**）、獨立／跨系列審查需求，以及是否有可重用的既有 Worker 上下文。
- **區分 Designer 與前端 Executor**：Designer 負責需求分析、資訊架構、視覺與互動流程規劃；前端 Executor 負責將已確認設計落地為程式碼。不因某模型擅長寫前端碼就自動列為優先 Designer（具體模型偏好見 `references/model-preferences.md`）。
- **不擅自覆寫或更換**：使用者選定的主控無須為迎合預設而切換模型；臨時指定不得覆寫 `model-preferences.md`；已確認計畫中不得擅自更換模型或角色。

## 3. 正式實作前的推薦、備用方案與確認

新功能、較大修改、大型重構、超範圍或變更角色模型分工前，向使用者簡要說明即可（微小任務無須長篇評估）：

1. 任務目標與預計修改內容／範圍。
2. 必要時簡述任務特性與複雜度判斷。
3. 推薦角色、模型、推理強度與簡短推薦原因。
4. 必要時提供替代方案或**預先確認的備用模型與切換條件**（按需以自然語言提出，不建 fallback 設定檔或自動切換機制）。
5. 受保護內容（既有 UI/UX、正式文件）與驗證／審查方式。

- **不重複確認**：使用者確認整體計畫（或已明確指定任務、範圍、分工並要求執行）後，已授權範圍內的正常 Worker 派遣、一般測試、獨立審查與 Reviewer 發現問題交回原 Executor 修正，均不再逐次詢問。若使用者已明確確認備用方案，且切換條件、範圍與授權皆符合，切換至該備用模型無須再次確認。
- **中途變更須再確認**：未事先確認的模型更換、重大推理強度調整或範圍擴張，須說明原因並向使用者確認。
- **獨立安全授權**：Git 寫入、Sandbox 權限提升與其他安全敏感操作仍須依原有規範獨立確認。

## 4. 彈性協作流程（按需選用，非強制狀態機）

- **A. 簡單維護**：`Coordinator → 直接實作 → 驗證`（低風險、範圍小不強制派遣）。
- **B. 日常開發（預設）**：`Coordinator → Executor 實作與測試 → Reviewer 獨立審查 → Executor 必要修正 → Coordinator 最終驗收`（具體個人預設模型配置見 `references/model-preferences.md`）。
- **C. UI/UX 導向開發**：`Coordinator → Designer 設計 → Executor 實作與測試 → Reviewer 審查 → Coordinator 功能及視覺驗收`（已確認設計為 Executor 約束，不順手改其他既有 UI/UX）。
- **D. 研究與技術分析**：`Coordinator → 一或多個 Researcher → 必要時獨立 Reviewer → Coordinator 整合分析`（唯讀研究為主，不強制寫碼）。

**流程原則**：自由組合角色，不為增加模型數而無意義派遣；獨立任務可平行（多個 Executor 須切清檔案範圍避免衝突），相依任務採序列；修正優先重用原 Executor 上下文，不進行無限審查循環。

## 5. 互補驗證、精簡溝通與 Orca 偏好

| 角色 | 主要驗證責任（互補、避免重複工作） |
|---|---|
| Executor | 功能實作、必要測試與執行證據 |
| Reviewer | 獨立上下文找錯、回歸、邊界條件、測試缺陷與越權檢查 |
| Coordinator | 需求一致性、審查判斷、UI/UX 視覺核對與最終驗收 |

- Coordinator 須查核實際 `git diff` 與必要證據，不無條件重跑全部測試或重做 Reviewer 工作；僅於證據不足、矛盾或高風險未驗證時補測。
- **精簡派遣與回報**：只提供目標、必要背景、允許範圍、受保護項目、驗收條件與該角色護欄摘要；一般任務透過 Orca 原生回報「修改摘要、測試結果、已知問題與未驗證事項」即可，不強制另建 Markdown 檔。
- **Orca 使用偏好**：優先使用 Orca 官方協作能力，不自行引入額外派遣框架、相容層或未授權外部工具；遵循官方事件驅動機制不自行輪詢；預設禁止 Worker 派生巢狀子 Worker；保留人工審批與 Sandbox（遇 Sandbox 阻擋必要驗證時優先走原生單次最小權限申請）；不自動 commit／push 或清理 Worktree；不將 Worktree 視為安全沙箱，亦不將私有檔（`TODO.md`、`docs/PRD.md`、`docs/private/`）寫入公開 `.worktreeinclude`。
