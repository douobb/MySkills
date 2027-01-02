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

## 4. 輕量化 Coordinator 與彈性協作組合

- **Coordinator 輕量化與上下文管理**：Coordinator 專注需求理解、規劃設計、技術裁決、分工協調、評估研究與審查意見及最終驗收；大量程式碼探索、技術研究、複雜除錯、實作與測試優先委派 Worker，不必重做已有充分證據的工作或讀遍所有細節（仍保留簡單低風險任務直處與重大決策／證據矛盾的深入判斷能力）。主控上下文優先保留有效需求、決策、限制、關鍵結論與證據定位，不例行載入完整 Worker 對話、長工具日誌或大量測試輸出；跨階段或累積無關歷史時按需透過 Orca Session／Handoff 接續（不設固定 Token 或百分比門檻）。
- **彈性參考組合（按需選用，非狀態機）**：
  - **簡單任務**：Coordinator 直接處理或交由單一 Worker，不強制研究或獨立審查。
  - **一般開發（預設）**：`Coordinator 規劃 → Executor 實作與測試 → 獨立 Reviewer → 必要修正 → Coordinator 驗收`（審查須獨立上下文，適合時優先跨模型系列）。
  - **研究先行（按需）**：`Coordinator 界定問題 → Researcher 技術研究 → Coordinator 評估與必要確認 → Executor 實作與測試 → 獨立 Reviewer → Coordinator 驗收`。已作為 Orca Coordinator 時，遇複雜技術調查、大量程式碼探索、外部評估或根因不明問題可按需推薦研究 Worker；適合 `engineering-investigation` 的複雜研究或除錯，派遣時明確要求該 Worker 使用該 Skill（Coordinator 無須先完整讀取並轉述其全部方法）。普通問答、簡單研究或需求明確時不強制派遣；純研究／規劃完成即回報，不自動授權實作。
  - **按需技術顧問**：當 Executor 遇無效反覆試錯、根因定位困難或重要跨模組契約歧義而回報時，Coordinator 可委派其他適合模型提供根因判斷與最小驗證方法，再交由原 Executor 驗證與續做；顧問不直接改碼、不接管原 Executor、不代主控裁決。
- **成果導向粒度與事件驅動等待**：依可獨立驗收成果拆分任務，不將閱讀、分析、撰碼、測試機械拆給多代理；相關工作合併給同一 Worker，僅於具實際收益、相依清楚且無寫入衝突時平行派遣（跨模組需明確介面與唯一整合負責人）。派遣完成無其他必要工作時，使用 Orca 原生等待與喚醒機制，不持續輪詢，亦不因 Worker 靜默誤判失敗或重複派遣（不干預 Orca 原生 heartbeat／ask／worker_done 機制）。

## 5. 派遣與驗收要點

- **最小必要派遣上下文**：只提供本次目標、必要背景、已確認決策、允許範圍、受保護項目、驗收條件與適用護欄摘要；長文件傳路徑或章節供按需讀取，續派只提供增量差異，不重貼 Orca 原生命令說明或已有效內容，不塞整份模型偏好，亦不因省 Token 省略安全護欄與驗收條件。前序成果供後續 Worker 使用前，須確認其於目標 Worktree／Sandbox 實際可讀（必要時提供授權定位或最小必要摘要，不靠提交私人報告、公開 `.worktreeinclude` 或繞過 Sandbox 共享；不可讀時不得默默重研或假裝已讀）。
- **審查派遣與驗收**：派遣獨立 Reviewer 時明確要求使用 `code-review` Skill，並傳遞需求、驗收條件、審查範圍、適用護欄及資料版本策略（若涉及）。Reviewer 裁決、返修收斂、雙向意圖與效果驗收及工作樹檢查（含 `git status --short`）依共用 `agent-collaboration.md` 執行；確認必要的修正優先重用原 Worker 上下文。
