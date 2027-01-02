# 個人模型偏好與額度參考（可隨時覆蓋）

本檔案為 `orca-collaboration` 的個人預設偏好參考，非強制綁定或自動 Router；實際選擇依 `SKILL.md` 優先順序與任務特性判斷，**臨時指定的模型不得自動覆寫本檔案**。

## 1. 模型定位總表

| 模型 | 預設推理強度 | 主要適用工作 | 次要或進階適用 |
|---|---|---|---|
| **Gemini 4 Neon** | Medium（複雜規劃 High） | Coordinator、UI/UX 與產品規劃 | Researcher、技術分析、小型任務直接實作 |
| **Gemini Helium** | High（官方預設；Medium 用於簡單功能／局部修改／明確規格；XHigh 僅用於 High 無法解決的困難任務，不作日常預設） | Antigravity 預設主力 Executor：一般功能開發、前後端實作、測試、維護、跨模組修改與精準程式碼修改 | 既有 UI/UX 設計落地、平行子任務 |
| **Gemini 4 Hydrogen** | Medium（複雜／跨模組 High） | 備用 Executor：前後端實作、Bug 修正、測試與維護（依實際表現、可用性與使用者偏好選用） | 既有 UI/UX 設計落地 |
| **Claude Sonnet 5.5** | 日常適中（複雜可提高） | 備援實作型 Worker（Antigravity 額度有限，不作日常預設）：日常功能、前端開發、既有碼維護、重構、Bug 修正、測試、設計落地 | 不列為 Coordinator、Design 或優先 Reviewer 候選（主要模型不可用／額度不足或使用者指定時推薦） |
| **Claude Opus 5.5** | Medium／High（依平台支援） | 備援進階選項（Antigravity 額度有限，不作日常預設）：進階 Reviewer、架構分析與深度審查、複雜 UI/UX 與資訊架構規劃、Researcher | 進階 Coordinator、複雜實作（需額外第三方觀點或使用者指定時推薦） |
| **GPT-6.3 Astra** | Medium（High 僅於高難度任務、深層除錯、複雜架構分析或 Medium 無法有效解決時推薦） | Codex 預設主力：Coordinator、技術研究、架構分析、深層除錯、按需 Technical Advisor、日常與複雜程式實作 | 進階審查（複雜、高風險、重大架構或 Sol 難以有效判斷時；不作日常預設 Reviewer）與跨系列交叉驗證 |
| **GPT-6.2 Sol** | Low／Medium | 日常預設獨立 Reviewer（Medium）；輕量開發、局部修正與範圍明確的任務 | 替代模型與輔助分析 |
| **GPT-6 Luna** | **Max**（維持既有習慣） | 輔助實作（批次、重複且規格明確工作、程式調查、測試補充）與 Codex 獨立模式原生 Subagent（`luna-worker.toml`） | 獨立明確子任務 |

> 實際模型 ID／slug 與推理強度以本機 `agy`、Codex 與 Orca 當前版本支援值為準，不硬編碼未確認參數。

## 2. 使用與選型偏好

- **推薦協作流程（可覆蓋，非強制分工）**：
  - 日常預設：`Neon Medium（主控與規劃）→ Helium High（實作與測試）→ Sol Medium（獨立審查）→ Neon Medium（驗收）`。
  - 研究先行（按需，非必要前置）：`Neon → Astra 研究 → 主控評估與使用者確認 → 適合的 Executor → Sol 或進階 Reviewer → Neon 驗收`。
  - Antigravity 額度不足時：`Neon → Astra Medium 實作 → Sol 或獨立 Astra 審查 → Neon`。
  - Codex 主導時：`Astra Medium` 作為 Coordinator，依任務複雜度推薦適合的 Executor 與 Reviewer。
- **Helium 推理強度考量**：Helium 採用 High 作為預設，係基於官方推薦設定與 Agentic Coding 整體執行效率考量，不宣稱 High 必然比 Medium 更節省訂閱額度；Coordinator 仍須依任務複雜度、風險、可用性與已知額度彈性推薦。
- **設計與前端實作區分**：日常 UI/UX 設計由 Coordinator 兼任；複雜 UI/UX 或資訊架構優先考慮 Neon、Astra，Opus 5.5 作為備援；Helium 維持主要設計落地與程式碼實作，Hydrogen、Sonnet 5.5 按需備援。
- **跨系列獨立審查**：日常獨立審查預設 Sol Medium；複雜、高風險或 Sol 難以有效判斷時優先考慮 Astra（Medium／High），Opus 5.5 作為備援；Helium、Hydrogen、Sonnet 不列為優先 Reviewer（不硬性禁止使用者指定），適合時優先與實作者採不同模型系列交叉驗證。

## 3. 額度與模型選擇原則

- **主要平台與備援定位**：Gemini 與 Codex 為主要工作平台，合理分攤研究、實作與審查；Claude 系列因額度較有限定位為備援。模型能力與任務適配優先，額度平衡其次，不為平衡額度增加無必要派遣。
- **保護 Coordinator 額度與上下文**：優先透過調整 Worker 分工（並將適合委派的大量技術研究與程式碼探索交給 Worker）保護既有 Coordinator 的額度與上下文，確有必要才使用 Handoff Skill 交接主控。
- 額度僅為模型推薦參考因素（非固定分工或自動切換）；僅在使用者提供額度資訊或平台具可驗證原生查詢時納入具體額度，**不自行推測剩餘額度、不直接跨平台換算百分比、不自動更換已確認的模型分工**。
