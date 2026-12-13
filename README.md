# MySkills — 跨平台專案工作流程 Skills 與按需多 Agent 協作

[English](README.en.md)

本儲存庫整理同時支援 **Codex** 與 **Google Antigravity** 的自訂專案工作流程 Skills、通用多 Agent 協作規範、精簡平台全域規範與安裝腳本。兩平台皆可獨立運作；需要使用 [Orca](https://github.com/stablyai/orca) 進行多模型協作時，按需啟用 `orca-collaboration` Skill 並搭配 Orca 官方 Skills。

## 四目錄架構與責任分工

```text
.
├── shared/
│   ├── skills/                     # 5 個跨平台共用工作流 Skills
│   └── rules/
│       └── agent-collaboration.md  # 通用角色職責、Worker 護欄、授權與越權驗收
├── codex/
│   ├── skills/                     # 3 個 Codex 適配 Skills（docs / git / handoff）
│   ├── agents/
│   │   └── luna-worker.toml        # Codex 原生 Subagent（gpt-6-luna + max）
│   └── AGENTS.md                   # Codex 精簡全域規範來源
├── antigravity/
│   ├── skills/                     # 3 個 Antigravity 適配 Skills（docs / git / handoff）
│   └── GEMINI.md                   # Antigravity 精簡全域規範來源（含按需協作入口）
├── orca/
│   └── skills/
│       └── orca-collaboration/
│           ├── SKILL.md                    # 角色導向協作流程、模型選擇優先序與確認機制
│           └── references/
│               └── model-preferences.md    # 獨立可覆蓋的個人預設模型與推理強度偏好
├── install.ps1
├── AGENTS.md                       # 僅管理 MySkills 儲存庫本身
├── .gitignore
├── README.md
└── README.en.md
```

| 層級 | 負責內容 |
|---|---|
| `codex/AGENTS.md`、`antigravity/GEMINI.md` | 各平台一般獨立開發規範、原生提問工具與安全底線 |
| `shared/rules/agent-collaboration.md` | 不綁定模型與工具的 5 角色職責（Coordinator／Designer／Executor／Reviewer／Researcher）、UI/UX 與正式文件保護、授權、Sandbox 與驗收標準 |
| `orca/skills/orca-collaboration/` | 角色導向彈性協作流程（預設日常 `Coordinator → Executor → Reviewer → Coordinator`）、實作前確認機制，以及可覆蓋的個人模型偏好（`references/model-preferences.md`） |
| Orca 官方 Skills（`orchestration`、`orca-cli`、`orca-computer-use`） | 實際派遣、任務管理、通訊與回報（由官方獨立安裝與維護，本儲存庫不複製） |

## Skill 列表與來源

| Skill | 位置 | 來源 | 說明 |
|---|---|---|---|
| `initialize-project-structure` | `shared/skills/` | 自行撰寫 | 在空白目錄建立最小化、技術無關的專案骨架與預設私有忽略規則 |
| `write-project-prd` | `shared/skills/` | 自行撰寫 | 建立或增量更新預設私有的 `docs/PRD.md` |
| `write-project-todo` | `shared/skills/` | 自行撰寫 | 建立或增量更新預設私有的 `TODO.md` 實作清單 |
| `write-project-readme` | `shared/skills/` | 自行撰寫 | 依儲存庫事實同步維護繁體中文與英文 README |
| `code-review` | `shared/skills/` | 外部 Skill 經個人微調 | 原始來源目前未確認；純唯讀審查，並支援多 Agent 獨立 Reviewer 檢核 |
| `manage-project-docs` | `codex/`、`antigravity/` | 自行撰寫 | 盤點與分類 `docs/` 獨立公開價值；各平台適配原生互動確認 |
| `manage-project-git` | `codex/`、`antigravity/` | 自行撰寫 | 安全初始化 Git、檢查機密與私有路徑、精確提交推送；各平台適配互動與沙盒邊界 |
| `manage-project-handoff` | `codex/`、`antigravity/` | 自行撰寫 | 維護單一私有短期交接快照 `docs/private/HANDOFF.md` |
| `orca-collaboration` | `orca/skills/` | 自行撰寫 | 選用；在 Orca 主 Agent 對話預設啟用（亦支援手動 `/orca-collaboration`），提供角色導向協作、可覆蓋模型偏好與實作前確認 |
| `ui-ux-pro-max` | 外部安裝 | 外部 Skill | 來自 [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)，需另行安裝 |

除上表明確標示的外部或改作 Skill 外，其餘 Skill 均為本儲存庫作者自行撰寫。詳細協作流程與模型偏好請見 [orca/skills/orca-collaboration/SKILL.md](orca/skills/orca-collaboration/SKILL.md) 與 [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md)。

## 安裝與啟用

### 1. 安裝 MySkills（核心 8 個 Skills 不依賴 Orca）

使用根目錄 [install.ps1](install.ps1)（PowerShell，Windows）：

```powershell
# 預覽變更（不寫入任何檔案）
.\install.ps1 -Target all -DryRun

# 僅安裝核心 Skills 與共用協作規範（不含 orca-collaboration）
.\install.ps1 -Target all

# 選擇性加裝 orca-collaboration（含 references/model-preferences.md）至所選目標平台
.\install.ps1 -Target all -IncludeOrca -DryRun
.\install.ps1 -Target all -IncludeOrca

# 一併備份並更新全域規範與 Codex Luna Subagent
.\install.ps1 -Target all -IncludeOrca -IncludeGlobalRules -IncludeCodexAgents
```

**安裝位置與安全保護：**

- **Skills**：Codex 對應 `%USERPROFILE%\.codex\skills\`；Antigravity 對應 `%USERPROFILE%\.gemini\config\skills\`（同名以平台專用覆蓋 `shared/`；`-IncludeOrca` 會將 `orca-collaboration` 及其 `references/` 同步至所選目標平台，讓 Antigravity 與 Codex 皆可擔任 Coordinator）。
- **共用協作規範**：同步 `shared/rules/agent-collaboration.md` 至 `%USERPROFILE%\.codex\references\` 與 `%USERPROFILE%\.gemini\config\skills\_shared\`（位於 Antigravity 允許讀取範圍內且不含 `SKILL.md`，不干擾單獨對話或 Codex `.rules` 目錄）。
- **預設模式（`Copy`）**：採實體目錄複製（可選 `-Mode Junction`）；絕不覆寫或刪除第三方 Skills（如 `ui-ux-pro-max`）、未知自訂 Skills、`config.toml` 或 `default.rules`，且預設不覆寫全域規範（須加 `-IncludeGlobalRules`／`-IncludeCodexAgents` 才會先 `.bak` 備份後更新）。

### 2. 選用：搭配 Orca 啟用多 Agent 協作

1. 依官方文件安裝 `agy` CLI（Windows PowerShell：`irm https://antigravity.google/cli/install.ps1 | iex`）與 [Orca Desktop](https://orca.dev/)，並於 Orca 設定啟用 Orchestration。
2. 透過官方方式獨立安裝 Orca 官方 Skills（本腳本不自動安裝外部工具）：

```bash
npx skills add https://github.com/stablyai/orca --skill orchestration --global
npx skills add https://github.com/stablyai/orca --skill orca-cli --global
# 按需安裝桌面與外部瀏覽器 GUI 操作能力
npx skills add https://github.com/stablyai/orca --skill orca-computer-use --global
```

3. **啟用與角色協作方式**：
   - **自動啟用與獨立隔離**：在 Orca 啟動且不具 Worker preamble 的主 Agent 對話中預設啟用 `orca-collaboration`（亦支援手動 `/orca-collaboration`）；一般獨立 Antigravity／Codex 對話不受干擾。
   - **角色導向、任務推薦與臨時指定模型**：角色（Coordinator／Designer／Executor／Reviewer／Researcher）與模型解耦，並區分 Designer 與前端 Executor。個人模型定位（Neon、Hydrogen、Sonnet 5.5、Opus 5.5、Astra 6.3、Sol、Luna Max）、複雜度與額度參考維護於 [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md)。Coordinator 會依實際任務特性主動推薦分工與理由，亦可於對話中直接臨時指定模型（不覆寫預設偏好檔）。
   - **正式實作前一次確認**：新功能或較大修改實作前，Coordinator 會簡要說明目標、範圍、推薦角色與模型理由、替代方案、受保護項目與驗證方式；確認一次即涵蓋該計畫內的正常派遣與審查修正（Git 寫入與 Sandbox 權限仍獨立授權）。

> [!NOTE]
> 已於本機 Windows 環境搭配 `agy` CLI 與 Orca Desktop 驗證預設日常協作流程（`Neon → Hydrogen → Sol → Neon`、重用 Executor、UI/UX 與正式文件護欄、Orca 內建瀏覽器與 Sandbox 單次最小權限核准）；本次新增的任務導向推薦、Codex 擔任 Orca Coordinator、GPT-6.3 Astra 與 Claude Sonnet／Opus 跨廠牌派遣可依實際任務逐步實測。

### 3. Codex 選用設定：非 Plan 模式同輪提問

若希望 Codex 在非 Plan 模式使用 `request_user_input`，可在 `%USERPROFILE%\.codex\config.toml` 啟用：

```toml
[features]
default_mode_request_user_input = true
```

已有 `[features]` 時僅加入該鍵值；此設定不取代系統權限授權，未啟用時各 Skill 仍可退回一般對話確認。[官方設定 Schema](https://developers.openai.com/codex/config-schema.json)

## 平台差異對照

| 項目 | Codex | Google Antigravity |
|---|---|---|
| 全域規範路徑 | `%USERPROFILE%\.codex\AGENTS.md` | `%USERPROFILE%\.gemini\GEMINI.md` |
| 全域 Skills 路徑 | `%USERPROFILE%\.codex\skills\` | `%USERPROFILE%\.gemini\config\skills\` |
| 共用協作規範路徑 | `%USERPROFILE%\.codex\references\agent-collaboration.md` | `%USERPROFILE%\.gemini\config\skills\_shared\agent-collaboration.md` |
| 原生多選提問 | `request_user_input` | `ask_question`（簡單確認／授權走一般對話） |
| 獨立模式 Subagent | `agents/luna-worker.toml`（Luna Max） | 原生子代理工具 |
| Orca 協作定位 | 主 Agent 可預設載入 `orca-collaboration` 擔任 Coordinator（統一走 Orca 派遣）；Worker 模式遵守共用護欄且不派生子代理 | Orca 主 Agent 預設載入 `orca-collaboration` 擔任 Coordinator（獨立模式不受影響） |
