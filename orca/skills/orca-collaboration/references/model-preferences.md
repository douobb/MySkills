# 個人模型偏好與額度參考（可隨時覆蓋）

本檔案為 `orca-collaboration` 的個人預設偏好參考，非強制綁定或自動 Router；實際選擇依 `SKILL.md` 優先順序與任務特性判斷，**臨時指定的模型不得自動覆寫本檔案**。

## 1. 模型定位總表

| 模型 | 預設推理強度 | 主要適用工作 | 次要或進階適用 |
|---|---|---|---|
| **Gemini 4 Neon** | Medium（複雜規劃 High） | Coordinator、UI/UX 與產品規劃 | Researcher、技術分析、小型任務直接實作 |
| **Gemini Helium** | High（官方預設；Medium 用於簡單功能／局部修改／明確規格；XHigh 僅用於 High 無法解決的困難任務，不作日常預設） | Antigravity 預設主力 Executor：一般功能開發、前後端實作、測試、維護、跨模組修改與精準程式碼修改 | 既有 UI/UX 設計落地、平行子任務 |
| **Gemini 4 Hydrogen** | Medium（複雜／跨模組 High） | 備用 Executor：前後端實作、Bug 修正、測試與維護（依實際表現、可用性與使用者偏好選用） | 既有 UI/UX 設計落地 |
| **Claude Sonnet 5.5** | 日常適中（複雜可提高） | 實作型 Worker：日常功能、前端開發、既有碼維護、重構、Bug 修正、測試、設計落地 | 不列為 Coordinator 或 Design 優先候選（不限制使用者另行指定） |
| **Claude Opus 5.5** | Medium／High（依平台支援） | 進階 Reviewer、架構分析與深度審查、複雜 UI/UX 與資訊架構規劃、Researcher | 進階 Coordinator、複雜實作 |
| **GPT-6.3 Astra** | Medium（High 僅於高難度任務、深層除錯、複雜架構分析或 Medium 無法有效解決時推薦） | Codex 預設主力：Coordinator、日常程式實作、複雜任務與獨立程式碼審查 | 複雜系統與架構分析、深層除錯、跨模組大型功能、長時間多步驟工程與跨系列交叉驗證 |
| **GPT-6.2 Sol** | Low／Medium | 輕量開發、局部修正、範圍明確的任務與替代模型（非 Codex 預設主力） | 替代 Reviewer 與輔助分析 |
| **GPT-6 Luna** | **Max**（維持既有習慣） | 輔助實作（批次、重複且規格明確工作、程式調查、測試補充）與 Codex 獨立模式原生 Subagent（`luna-worker.toml`） | 獨立明確子任務 |

> 實際模型 ID／slug 與推理強度以本機 `agy`、Codex 與 Orca 當前版本支援值為準，不硬編碼未確認參數。

## 2. 使用與選型偏好

- **推薦協作流程（可覆蓋，非強制分工）**：
  - 日常預設：`Neon Medium（主控與規劃）→ Helium High（實作與測試）→ Astra Medium（獨立審查）→ Neon Medium（驗收）`。
  - Antigravity 額度不足時：`Neon → Astra Medium 實作 → Sol 或獨立 Astra 審查 → Neon`。
  - Codex 主導時：`Astra Medium` 作為 Coordinator，依任務複雜度推薦適合的 Executor 與 Reviewer。
- **Helium 推理強度考量**：Helium 採用 High 作為預設，係基於官方推薦設定與 Agentic Coding 整體執行效率考量，不宣稱 High 必然比 Medium 更節省訂閱額度；Coordinator 仍須依任務複雜度、風險、可用性與已知額度彈性推薦。
- **設計與前端實作區分**：日常 UI/UX 設計由 Coordinator 兼任；複雜 UI/UX 或資訊架構優先考慮 Neon、Opus 5.5 或 Astra；Helium 與 Sonnet 5.5 主責設計落地與程式碼實作（Hydrogen 作為備用）。
- **跨系列獨立審查**：一般審查預設 Astra Medium，高風險或重大架構可選 Astra High 或 Opus 5.5，輕量或替代審查可選 Sol；適合時優先與實作者採不同模型系列交叉驗證。

## 3. 額度與模型選擇原則

- 額度屬於模型推薦的參考因素，而非固定分工或自動切換條件；某平台或模型系列額度偏低時，優先選用其他具備適當能力且可用的模型，以平衡品質與額度消耗。
- 優先維持目前 Coordinator 與既有上下文，透過調整 Worker 分工降低切換成本；必要時才使用 Handoff Skill 交接主控。
- 僅在使用者提供額度資訊，或平台具備可驗證的原生查詢能力時，將具體剩餘額度納入判斷；**不自行推測剩餘額度、不假設不同平台百分比可直接換算、不擅自變更已確認的模型分工**。
