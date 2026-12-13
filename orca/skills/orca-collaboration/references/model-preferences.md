# 個人模型偏好與額度參考（可隨時覆蓋）

本檔案為 `orca-collaboration` 的個人預設偏好參考，非強制綁定或自動 Router；實際選擇依 `SKILL.md` 優先順序與任務特性判斷，**臨時指定的模型不得自動覆寫本檔案**。

## 1. 模型定位總表

| 模型 | 預設推理強度 | 主要適用工作 | 次要或進階適用 |
|---|---|---|---|
| **Gemini 4 Neon** | Medium（複雜規劃 High） | Coordinator、UI/UX 與產品規劃 | Researcher、技術分析、小型任務直接實作 |
| **Gemini 4 Hydrogen** | Medium（複雜／跨模組 High） | 日常前後端實作、Bug 修正、測試與維護 | 依已確認 UI/UX 設計落地實作 |
| **Claude Sonnet 5.5** | 日常適中（複雜可提高） | 實作型 Worker：日常功能、前端開發、既有碼維護、重構、Bug 修正、測試、設計落地 | 不列為 Coordinator 或 Design 優先候選（不限制使用者另行指定） |
| **Claude Opus 5.5** | Medium／High（依平台支援） | 進階 Reviewer、架構分析與深度審查、複雜 UI/UX 與資訊架構規劃、Researcher | 進階 Coordinator、複雜實作 |
| **GPT-6.3 Astra** | Medium（複雜 High，極困難可更高，不預設全 Max） | 進階 Coordinator／實作／Reviewer、複雜系統與演算法、跨模組大型功能、久解未癒 Bug、長時間多步驟工程、複雜研究 | 重要資料正確性／相容性與跨系列交叉分析 |
| **GPT-6.2 Sol** | Medium（複雜實作／重要審查 High） | 日常 Reviewer、核心邏輯／演算法／跨模組實作、邊界條件與回歸分析 | 替代 Coordinator、輔助 Researcher |
| **GPT-6 Luna** | **Max**（維持既有習慣） | 輔助實作（批次、重複且規格明確工作、程式調查、測試補充）與 Codex 獨立模式原生 Subagent（`luna-worker.toml`） | 獨立明確子任務 |

> 實際模型 ID／slug 與推理強度以本機 `agy`、Codex 與 Orca 當前版本支援值為準，不硬編碼未確認參數。

## 2. 使用與選型偏好

- **日常預設流程**：`Neon → Hydrogen → Sol → Neon`，僅作為可覆蓋預設，依任務複雜度、模型適配度、風險與效率彈性選用（不強制所有高複雜度任務皆用旗艦模型）。
- **設計與前端實作區分**：日常 UI/UX 設計由 Coordinator 兼任；複雜 UI/UX 或資訊架構優先考慮 Neon、Opus 5.5 或 Astra；Hydrogen 與 Sonnet 5.5 主責設計落地與程式碼實作。
- **跨系列獨立審查**：一般審查預設 Sol Medium，高風險或重大架構可選 Sol High、Opus 5.5 或 Astra，適合時優先與實作者採不同模型系列交叉驗證。

## 3. 額度與模型選擇原則

- 額度屬於模型推薦的參考因素，而非固定分工或自動切換條件；某平台或模型系列額度偏低時，優先選用其他具備適當能力且可用的模型，以平衡品質與額度消耗。
- 優先維持目前 Coordinator 與既有上下文，透過調整 Worker 分工降低切換成本；必要時才使用 Handoff Skill 交接主控。
- 僅在使用者提供額度資訊，或平台具備可驗證的原生查詢能力時，將具體剩餘額度納入判斷；**不自行推測剩餘額度、不假設不同平台百分比可直接換算、不擅自變更已確認的模型分工**。
