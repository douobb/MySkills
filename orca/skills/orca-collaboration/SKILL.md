---
name: orca-collaboration
description: >
  使用 Orca Orchestration 進行多 Agent 協作時，套用個人任務導向模型推薦、
  可覆蓋模型偏好、實作前確認、獨立審查與驗收原則。適用於 Orca 啟動的主 Agent
  （Antigravity 或 Codex）或手動 `/orca-collaboration` 啟用；不適用於獨立對話或受派遣 Worker。
---

# Orca 個人協作策略

本 Skill 定義個人使用 Orca 進行多 Agent 協作的偏好與決策原則（不含 Orca CLI 指令手冊或固定模型名稱）。

## 1. 原生協作原則

- 實際派遣、任務管理、通訊、提問與工作區操作一律遵循 Orca 官方 Skills（`orchestration`、`orca-cli`，按需 `orca-computer-use`），不自行引入額外派遣框架、相容層或未授權外部工具。
- 載入後讀取共用協作護欄（Antigravity：`~/.gemini/config/skills/_shared/agent-collaboration.md`；Codex：`~/.codex/references/agent-collaboration.md`）與 [references/model-preferences.md](references/model-preferences.md)。
- Codex 擔任 Orca Coordinator 時，統一走 Orca Orchestration，不混用內部原生 Subagent。
- 若缺少必要 Skill、派遣不可用或受阻，須如實回報原因與可行處理方式，不得宣稱已啟用協作卻未派遣，亦不得未經確認默默由主控包辦全部工作。
- 不將 Worktree 視為安全沙箱，不將私有檔（`TODO.md`、`docs/PRD.md`、`docs/private/`）寫入公開 `.worktreeinclude`；不自動 commit／push 或清理 Worktree。

## 2. 任務導向模型推薦

**選擇優先順序**：
1. 使用者本次任務明確指定的模型與分工（僅在不可用、明顯不適合或高風險時補說明與替代建議）。
2. 目前任務已確認的模型分工。
3. 專案或對話中持續適用的模型偏好（不適合新任務時先說明原因並提替代，不得未經確認自行更換）。
4. 依實際任務特性結合 [references/model-preferences.md](references/model-preferences.md) 主動推薦；不可用或額度不足時如實回報並提替代方案。

**判斷原則**（以自然語言判斷，不建評分矩陣、Router、Profile 或自動切換）：
- 先前任務的選擇不自動鎖定後續所有任務；新任務依任務類型、複雜度、修改範圍與風險、模型能力與可用性、已知額度（無資訊時不推測剩餘額度）、獨立／跨系列審查需求及可重用 Worker 上下文綜合推薦。
- 區分 Design 規劃（需求、資訊架構、互動流程）與前端實作落地（將已確認設計轉為程式碼），不因擅寫前端碼就列為優先設計者。
- 使用者選定的主控無須為迎合預設而切換；臨時指定不得覆寫 `model-preferences.md`。

## 3. 實作前確認

新功能、較大修改、大型重構、超範圍或變更模型分工前，向使用者簡要說明（微小任務免長篇評估）：

1. 任務目標與預計修改範圍。
2. 必要時簡述任務特性與複雜度。
3. 推薦工作職責、模型、推理強度與簡短原因。
4. 必要時提供替代方案或預先確認的備用模型與切換條件。
5. 受保護項目（既有 UI/UX、正式文件）與驗證／審查方式。

- **不重複確認**：使用者確認整體計畫（或已明確指定任務、範圍、分工並要求執行）後，授權範圍內的正常派遣、一般測試、獨立審查與審查問題交回原 Worker 修正，均不再逐次詢問。若已明確確認備用方案且條件、範圍與授權皆符合，切換無須重問。
- **中途變更與安全授權**：未事先確認的模型更換、重大強度調整或範圍擴張須先確認；Git 寫入與 Sandbox 系統權限核准仍依既有規範獨立處理。

## 4. 協作流程原則

- **簡單低風險任務**：由 Coordinator 直接處理或單一 Worker 完成，不強制派遣。
- **一般程式開發（預設）**：`Coordinator 規劃 → Worker 實作與測試 → 獨立 Worker 審查 → 必要修正 → Coordinator 驗收`。審查須獨立於實作者的上下文（適合時優先跨模型系列），同 Agent 自查不算獨立審查。
- **其他任務**：設計、研究、分析等依實際需要自由安排，不硬套開發流程；獨立任務可平行（多個實作 Worker 須切清檔案範圍避免衝突），相依任務採序列。

## 5. 派遣與驗收要點

- 派遣只提供目標、必要背景、允許範圍、受保護項目、驗收條件與適用護欄摘要；不將整份模型偏好或所有全域規範塞給 Worker，不自訂 JSON 協議或強制另建 Markdown 報告檔。
- Coordinator 核對實際 `git diff` 與必要證據完成驗收，不無條件重跑全部測試或重複審查；僅於證據不足、矛盾或高風險未驗證時補測。
- 派遣獨立 Reviewer 進行程式碼審查時，須明確要求使用 `code-review` Skill，並傳遞本次已確認的需求、驗收條件、適用護欄及資料版本策略（若涉及）；Reviewer 維持唯讀職責。Coordinator 獨立評估審查證據、修正必要性與成本（不自動採納所有建議），僅將確認必要的問題交回原 Worker（優先重用上下文並允許更簡單充分的修正）；後續審查聚焦修正內容與回歸，已符合需求與驗收條件且無重大實質缺陷即停止，不為追求零 finding 反覆循環。
