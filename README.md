# MySkills

[English](README.en.md)

本儲存庫管理 **Codex** 與 **Google Antigravity** 的個人專案工作流 Skills、精簡全域規範與多 Agent 協作護欄。兩平台皆可獨立運作；在 [Orca](https://github.com/stablyai/orca) 進行多模型協作時，由 Orca 官方 Skills 負責原生派遣與通訊，本儲存庫僅提供選用的 `orca-collaboration` 個人模型偏好與品質護欄。

## 五目錄架構與責任分工

```text
.
├── shared/
│   ├── skills/                     # 7 個跨平台共用工作流 Skills（含 project-context、engineering-investigation）
│   └── rules/
│       └── agent-collaboration.md  # 多 Agent 協作護欄（修改範圍、UI/UX、文件、審查與安全）
├── codex/
│   ├── skills/                     # 3 個 Codex 適配 Skills（docs / git / handoff）
│   ├── agents/
│   │   └── luna-worker.toml        # Codex 原生 Subagent（gpt-6-luna + max）
│   └── AGENTS.md                   # Codex 精簡全域規範來源
├── antigravity/
│   ├── skills/                     # 3 個 Antigravity 適配 Skills（docs / git / handoff）
│   └── GEMINI.md                   # Antigravity 精簡全域規範來源
├── orca/
│   └── skills/
│       └── orca-collaboration/
│           ├── SKILL.md                    # 個人任務導向模型推薦、實作前確認與協作偏好
│           └── references/
│               └── model-preferences.md    # 獨立可覆蓋的個人模型與額度參考
├── MyVault/
│   ├── AGENTS.md                   # MyVault 個人知識庫總管 Agent 規範（權威來源）
│   ├── README.md                   # 三層架構、部署方式與建置 Roadmap
│   └── templates/                  # 核心專案與跨專案知識範本
├── install.ps1
├── AGENTS.md                       # 僅管理 MySkills 儲存庫本身
├── .gitignore
├── README.md
└── README.en.md
```

| 層級 | 負責內容 |
|---|---|
| `codex/AGENTS.md`、`antigravity/GEMINI.md` | 各平台一般開發偏好、原生提問工具、安全底線與精簡 Orca 協作入口 |
| `shared/rules/agent-collaboration.md` | 跨平台多 Agent 協作護欄（最小修改、UI/UX 與正式文件保護、獨立唯讀審查、授權與輕量越權檢查） |
| `orca/skills/orca-collaboration/` | 選用個人協作策略：任務導向模型推薦、實作前一次確認與可覆蓋模型偏好（`references/model-preferences.md`） |
| `MyVault/` | 個人 Markdown 知識庫（MyVault）總管 Agent 規範、三層架構說明與核心範本（搭配 `project-context` 共用 Skill） |
| Orca 官方 Skills（`orchestration`、`orca-cli`、`orca-computer-use`） | 原生派遣、任務管理、通訊、提問與回報（由官方獨立安裝維護，本儲存庫不複製） |

## Skill 列表與來源

| Skill | 位置 | 來源 | 說明 |
|---|---|---|---|
| `initialize-project-structure` | `shared/skills/` | 自行撰寫 | 在空白目錄建立最小化、技術無關的專案骨架與預設私有忽略規則 |
| `write-project-prd` | `shared/skills/` | 自行撰寫 | 建立或增量更新預設私有的 `docs/PRD.md` |
| `write-project-todo` | `shared/skills/` | 自行撰寫 | 建立或增量更新預設私有的 `TODO.md` 實作清單 |
| `write-project-readme` | `shared/skills/` | 自行撰寫 | 依儲存庫事實同步維護繁體中文與英文 README |
| `code-review` | `shared/skills/` | 外部 Skill 經個人微調 | 原始來源目前未確認；純唯讀審查，並支援多 Agent 獨立審查檢核 |
| `engineering-investigation` | `shared/skills/` | 自行撰寫 | 針對複雜技術選型、根因不明 Bug、跨模組問題與效能瓶頸進行可證偽調查與實驗分析 |
| `project-context` | `shared/skills/` | 自行撰寫 | 連接個人 Markdown 知識庫 MyVault：按需讀取專案脈絡與跨專案知識、更新自身專案進度與決策、整理研究與遷移文件（不執行 MyVault Git 同步） |
| `manage-project-docs` | `codex/`、`antigravity/` | 自行撰寫 | 盤點與分類 `docs/` 獨立公開價值；各平台適配原生互動確認 |
| `manage-project-git` | `codex/`、`antigravity/` | 自行撰寫 | 安全初始化 Git、檢查機密與私有路徑、精確提交推送；各平台適配互動與沙盒邊界 |
| `manage-project-handoff` | `codex/`、`antigravity/` | 自行撰寫 | 維護單一私有短期交接快照 `docs/private/HANDOFF.md` |
| `orca-collaboration` | `orca/skills/` | 自行撰寫 | 選用；於 Orca 主 Agent 對話預設啟用（亦支援 `/orca-collaboration`），提供個人任務導向模型推薦與協作偏好 |
| `ui-ux-pro-max` | 外部安裝 | 外部 Skill | 來自 [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)，需另行安裝 |

除上表明確標示的外部或改作 Skill 外，其餘 Skill 均為本儲存庫作者自行撰寫。詳細協作偏好請見 [orca/skills/orca-collaboration/SKILL.md](orca/skills/orca-collaboration/SKILL.md) 與 [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md)。

## 安裝與啟用

### 1. 安裝 MySkills（核心 10 個 Skills 不依賴 Orca）

使用根目錄 [install.ps1](install.ps1)（PowerShell，Windows）：

```powershell
# 預覽變更（不寫入任何檔案）
.\install.ps1 -Target all -DryRun

# 僅安裝核心 Skills 與共用協作護欄（不含 orca-collaboration）
.\install.ps1 -Target all

# 選擇性加裝 orca-collaboration（含 references/model-preferences.md）至所選目標平台
.\install.ps1 -Target all -IncludeOrca -DryRun
.\install.ps1 -Target all -IncludeOrca

# 一併備份並更新全域規範與 Codex Luna Subagent
.\install.ps1 -Target all -IncludeOrca -IncludeGlobalRules -IncludeCodexAgents
```

**安裝位置與安全保護：**

- **受管同名同步與第三方保護**：Codex 對應 `%USERPROFILE%\.codex\skills\`；Antigravity 對應 `%USERPROFILE%\.gemini\config\skills\`（同名以平台專用覆蓋 `shared/`）。安裝腳本僅同步並取代本儲存庫受管的同名 Skill（如需保留個人修改請先同步回本儲存庫或自行備份），不會覆寫或刪除其他不同名的第三方或自訂 Skills（如 `ui-ux-pro-max`）。`-IncludeOrca` 僅控制本次是否安裝／更新 `orca-collaboration`，省略時不會移除先前已安裝的版本。
- **共用協作護欄**：同步 `shared/rules/agent-collaboration.md` 至 `%USERPROFILE%\.codex\references\` 與 `%USERPROFILE%\.gemini\config\skills\_shared\`（位於 Antigravity 可讀範圍內且不含 `SKILL.md`，不干擾單獨對話或 Codex `.rules`）。
- **預設模式（`Copy`）**：採實體目錄複製（可選 `-Mode Junction`）；不碰觸 `config.toml` 或 `default.rules`，且預設不覆寫全域規範（須加 `-IncludeGlobalRules`／`-IncludeCodexAgents` 才會先 `.bak` 備份後更新）。

### 2. 選用：搭配 Orca 啟用多 Agent 協作

1. 依官方文件安裝 `agy` CLI（Windows PowerShell：`irm https://antigravity.google/cli/install.ps1 | iex`）與 [Orca Desktop](https://orca.dev/)，並於 Orca 設定啟用 Orchestration。
2. 透過官方方式獨立安裝 Orca 官方 Skills（本腳本不自動安裝外部工具）：

```bash
npx skills add https://github.com/stablyai/orca --skill orchestration --global
npx skills add https://github.com/stablyai/orca --skill orca-cli --global
# 按需安裝桌面與外部瀏覽器 GUI 操作能力
npx skills add https://github.com/stablyai/orca --skill orca-computer-use --global
```

3. **協作使用方式**：
   - **自動啟用與獨立隔離**：在 Orca 主 Agent 對話進入程式開發時預設啟用 `orca-collaboration`（亦支援 `/orca-collaboration`）；獨立 Antigravity／Codex 對話與受派遣 Worker 互不干擾。
   - **任務導向推薦與實作前確認**：新功能或較大修改前，Coordinator 依任務特性與 [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md) 簡要說明目標、範圍、推薦分工（可附備用方案）、受保護項目與驗證方式；一次確認即涵蓋授權範圍內的正常派遣與審查修正（Git 寫入與 Sandbox 權限仍獨立授權）。臨時指定模型不覆寫偏好檔。

> [!NOTE]
> 已於本機 Windows 環境搭配 `agy` CLI 與 Orca Desktop 驗證預設日常協作流程（`Neon → Hydrogen → Sol → Neon`、重用 Worker 修正、UI/UX 與正式文件護欄、Orca 內建瀏覽器與 Sandbox 單次最小權限核准）；Codex 擔任 Orca Coordinator、Claude／Astra Worker、備用模型切換與跨平台主控交接等情境尚待實際派遣驗證。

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
| 共用協作護欄路徑 | `%USERPROFILE%\.codex\references\agent-collaboration.md` | `%USERPROFILE%\.gemini\config\skills\_shared\agent-collaboration.md` |
| 原生多選提問 | `request_user_input` | `ask_question`（簡單確認／授權走一般對話） |
| 獨立模式 Subagent | `agents/luna-worker.toml`（Luna Max） | 原生子代理工具 |
| Orca 協作入口 | 主 Agent 預設載入 `orca-collaboration`（走 Orca 原生派遣）；Worker 遵守共用護欄且不混用原生 Subagent | 主 Agent 預設載入 `orca-collaboration`；獨立模式不受影響 |

## 參考與致謝

MySkills 參考下列開源專案的工程理念與工作方法，並依個人使用需求重新整理並整合至既有 Skills 與規範中，不依賴其完整工作流：

- [Cyber Slave Owner](https://github.com/1314521gjy/cyber-slave-owner)：多 Agent 協作、工程調查、效果驗證與上下文管理。
- [pstack](https://github.com/cursor/plugins/tree/main/pstack)：程式碼精簡、工程設計、證據導向驗證與防止重複錯誤。
- [Matt Pocock Skills](https://github.com/mattpocock/skills)：測試驅動開發、領域建模、模組設計與 Agent 文件撰寫。
