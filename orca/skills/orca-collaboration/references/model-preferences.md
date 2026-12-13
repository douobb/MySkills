# 個人模型偏好、複雜度與額度原則參考（可隨時覆蓋）

本檔案僅為 `orca-collaboration` 的**個人預設偏好與判斷參考**，不是強制模型分工或自動化 Router。實際選擇依 `SKILL.md` 的優先順序與任務特性判斷，且**臨時指定的模型不得自動覆寫本檔案**。

## 1. 模型偏好總表

| 角色 | 預設偏好 | 替代或進階選項 |
|---|---|---|
| Coordinator | Gemini 4 Neon (Medium) | GPT-6.3 Astra、Claude Opus 5.5、GPT-6.2 Sol |
| Designer | Coordinator 兼任、Neon | Claude Opus 5.5、GPT-6.3 Astra（日常由 Coordinator 兼任；複雜 UI/UX 或資訊架構優先考慮這三者） |
| Executor | Gemini 4 Hydrogen (Medium) | Claude Sonnet 5.5、GPT-6.2 Sol、GPT-6 Luna (Max)、GPT-6.3 Astra、Claude Opus 5.5（Sonnet 與 Hydrogen 主責設計落地與程式碼實作） |
| Reviewer | GPT-6.2 Sol (Medium) | Claude Opus 5.5、GPT-6.3 Astra |
| Researcher | 依任務特性選擇 | Neon、Claude Opus 5.5、GPT-6.3 Astra |

> 實際模型 ID／slug 與推理強度以本機 `agy`、Codex 與 Orca 當前版本支援值為準，不硬編碼未確認參數。

## 2. 各模型定位與推理強度偏好

- **Gemini 4 Neon**：主要擔任 Coordinator、Designer（需求溝通、產品規劃、UI/UX 設計）；次要擔任 Researcher、技術方案分析、小型任務直接實作。預設 Medium，複雜規劃用 High。
- **Gemini 4 Hydrogen**：主要擔任日常 Executor（前後端功能實作、Bug 修正、測試與維護）。預設 Medium，複雜或跨模組實作用 High。
- **Claude Sonnet 5.5**：主要定位為 Worker，以 Executor 為主（日常功能、前端程式開發、既有碼維護、重構、Bug 修正、測試撰寫、依已確認 UI/UX 設計落地實作）。**不列為 Designer 或 Coordinator 優先候選**（不限制使用者另行指定）。優先採用適合日常實作的推理強度，複雜任務可提高強度。
- **Claude Opus 5.5**：主要擔任進階 Reviewer、架構分析與深度審查、複雜 UI/UX 與資訊架構／互動流程規劃、Researcher；次要擔任進階 Coordinator、複雜 Executor。依任務採用 Medium、High 或平台支援之適當強度。
- **GPT-6.3 Astra**：主要擔任進階 Coordinator、進階 Executor、進階 Reviewer、複雜系統設計與架構分析、Researcher（複雜演算法與核心邏輯、跨模組大型功能、困難／久解未癒 Bug、大型專案理解、重要審查、長時間多步驟工程、複雜研究與數據分析）。預設 Medium，複雜任務用 High，特別困難任務可考慮更高強度，不預設全用 Max。
- **GPT-6.2 Sol**：主要擔任日常 Reviewer、日常及進階 Executor（核心邏輯、演算法、跨模組實作、邊界條件與回歸分析）；次要擔任替代 Coordinator、輔助 Researcher。預設 Medium，複雜實作與重要審查用 High。
- **GPT-6 Luna**：主要擔任輔助 Executor（批次、重複且規格明確的工作、程式碼調查、測試與輔助修改）及 Codex 獨立模式原生 Subagent（`luna-worker.toml`）。**維持 Max reasoning effort**。

## 3. 任務複雜度與模型推薦參考（自然語言判斷，無評分公式）

- **低複雜度**（局部樣式、簡單 Bug、小範圍明確修改、重複／批次工作）：推薦 Coordinator 直接處理、Hydrogen Medium 或 Luna Max；不強制派遣。
- **中等複雜度**（一般新功能、React／前端互動、既有功能修改、標準後端 API、明確範圍多檔實作、一般測試補強）：推薦 Hydrogen Medium、Sonnet 5.5 或 Sol Medium；可安排 Sol 或其他合適模型獨立審查。
- **高複雜度**（複雜演算法與核心業務邏輯、跨模組大型功能、重要狀態管理、架構修改、複雜非同步／並行、資料同步與一致性）：推薦 Sol High、Astra Medium／High、Opus 5.5，或任務適合時用 Hydrogen High／Sonnet；依風險安排 Sol、Astra 或 Opus 獨立審查。
- **特別困難或高風險**（多次未解 Bug、重大架構遷移、複雜研究方法與實驗流程、長期工程分析、重要資料正確性／相容性）：可考慮 Astra High 或更高強度、Opus 5.5，以及跨模型系列交叉分析與審查；不必所有高複雜度任務都用旗艦模型。

## 4. 額度與模型選擇原則

- 日常預設分工為 Neon → Hydrogen → Sol → Neon，但可依任務性質、複雜程度及使用者偏好調整。
- 額度狀況屬於模型推薦的參考因素，而非固定分工或自動切換條件。
- 當某平台或模型系列額度偏低時，優先考慮其他具備適當能力且可用的模型，以平衡實作品質與額度消耗。
- 優先維持目前 Coordinator 與既有上下文，透過調整 Worker 分工降低切換成本；必要時才使用 Handoff Skill 交接主控。
- 模型推薦須考量任務複雜程度、風險、模型能力、推理強度及已知額度，而非單純選擇最強模型或剩餘額度最多的模型。
- 僅在使用者提供額度資訊，或平台具備可驗證的原生查詢能力時，將具體剩餘額度納入判斷。
- 不自行推測剩餘額度，不假設不同平台額度百分比可直接換算，不擅自變更已確認的模型分工。
