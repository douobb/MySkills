# MySkills 儲存庫專案規範

本檔案僅規範 `MySkills` 儲存庫本身的維護作業；各平台全域規範分別維護於 `codex/AGENTS.md` 與 `antigravity/GEMINI.md`，通用協作規範維護於 `shared/rules/agent-collaboration.md`，Orca 個人協作策略維護於 `orca/skills/orca-collaboration/SKILL.md`，MyVault 個人知識庫總管設定維護於 `MyVault/`，彼此不混用。

## 語言與檔案慣例

- 使用繁體中文（台灣）撰寫回覆、Skill 內容、規範文件與 commit message；程式碼、指令、路徑與識別字保留原文。
- 各 Skill 僅維護單一份繁體中文 `SKILL.md`（不維護英文 `SKILL_en.md` 副本），YAML `name` 使用英文 kebab-case。
- 專案根目錄 `README.md` 與 `README.en.md` 維持語意同步。

## 五目錄與跨平台維護原則

- `shared/`：維護跨平台共用 Skills（`skills/`）與通用多 Agent 協作護欄（`rules/agent-collaboration.md`）；不得硬編碼單一平台專用工具名稱、模型名稱、推理強度或 Orca CLI 操作指令。
- `codex/`：維護 Codex 專用 Skills、原生 Subagent 設定（`agents/luna-worker.toml`，保留 `gpt-6-luna`＋`max`）與全域規範來源（`AGENTS.md`），完整保留獨立模式原體驗，並提供精簡 Orca 協作入口；模型偏好與協作策略由 `orca-collaboration` 維護。
- `antigravity/`：維護 Antigravity 專用 Skills 與精簡全域規範來源（`GEMINI.md`），僅保留精簡 Orca 協作入口，不於全域規範內塞入完整模型策略。
- `orca/`：維護 Orca 個人協作策略 Skill（`skills/orca-collaboration/SKILL.md`）與獨立可覆蓋模型偏好（`skills/orca-collaboration/references/model-preferences.md`）；不複製、修改 Orca 官方 Skills（`orchestration`、`orca-cli`、`orca-computer-use`），亦不自建派遣腳本、Adapter、Model Router、Plugin 或 Hook。
- `MyVault/`：維護個人 Markdown 知識庫（MyVault）總管 Agent 規範（`AGENTS.md`）、架構與部署說明（`README.md`）及核心範本（`templates/`）之權威來源；獨立於特定筆記軟體與展示層框架，不包含本機絕對路徑或私人筆記內容。
- 同名 Skill 允許在兩平台維護各自完整的 `SKILL.md`；不建立無實際用途的空目錄或檔案。

## 安全、隱私與交付

- 嚴禁將本機個人設定（如 `config.toml`、`default.rules`）、憑證、Token、API Key、個資或本機絕對路徑納入公開儲存庫。
- `TODO.md`、`docs/PRD.md`、`docs/private/` 預設私有且受 `.gitignore` 保護；公開文件不提及或揭露私有規劃內容（必要安裝與忽略規則說明除外）。
- 修改安裝腳本時，先於隔離臨時目錄驗證，不得直接以破壞性測試操作本機正式環境；修改正式全域環境前須提供 Dry Run 預覽並取得確認。
- 未經明確授權不得執行 `git commit`、`git push` 或破壞性 Git 操作。

## Skill 維護與效果驗證

- 修改 Skill 前先辨識真正問題：未載入時檢查安裝位置、發現機制與 Description；不必要時被載入則收緊觸發與排除條件；已載入但判斷錯誤再調整內文與反例；工具不可用時不盲目堆疊提示詞；既有校驗、測試或範本可解的問題不重複寫規則；偶發個案不改全域 Skill；已有等價能力時優先整併。
- Agent 反覆發生同類錯誤時，優先評估能否透過架構、型別、既有 Lint、測試或自動化檢查消除根因，而非持續堆疊文字規範；若可靠且經驗證的自動化機制已能完全取代某項重複指令，可精簡該指令（涉及使用者授權、安全、隱私與無法完全自動化的判斷規則仍須保留；不強制每次任務執行回顧）。
- 必要時透過代表性情境比較調整前後的觸發、交付品質、返工、任務耗時與可取得的實際消耗，維持模型、推理強度、任務、專案版本與起始環境可比性；不以小樣本宣稱穩定節省比例，亦不混淆上下文占用、Token 用量與訂閱額度。不新增大型評測框架，依修改風險執行必要靜態與代表性驗證即可。
