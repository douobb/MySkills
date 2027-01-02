# MyVault 個人知識庫整合方案

本目錄為 **MyVault 個人知識與專案管理中樞** 在 MySkills 中的權威設定來源，集中管理總管 Agent 規範、知識庫架構、Frontmatter 慣例與核心範本。

## 1. 三層架構原則與角色分工

MyVault 是獨立於任何筆記軟體的 Markdown 個人知識庫，明確分離以下三層：

- **資料層**：MyVault、標準 Markdown、YAML Frontmatter、Git（私人 GitHub Repository）。
- **協作層**：MySkills、`project-context` Skill、各專案 Agent、MyVault 總管 Agent。
- **展示層**：MyVault 統一 Web 前端或其他可選 Markdown 閱讀／編輯工具（例如 Obsidian 僅作為可選工具，非必要依賴）。

各專案 Agent 不依賴也不需要了解展示層的實作技術；未來更換前端框架不應影響既有文件規範與 Agent 工作流程。

| 參與角色 | 使用方式 | 讀取權限 | 寫入權限 | Git 操作 |
|---|---|---|---|---|
| **MyVault 總管 Agent** | 開啟 MyVault 工作區並明確以總管身分運作（載入根目錄 `AGENTS.md`） | 整個 MyVault | 整個 MyVault（含統一展示介面） | 唯一負責全面敏感檢查與同步私人 Repo |
| **各專案主控 Agent**（Codex／Antigravity／Orca） | 透過 `MY_VAULT_ROOT` 與 `project-context` Skill 連接 MyVault | 按需讀取整個 MyVault（禁止整庫盲掃） | 僅限自身 `projects/<project>/`（**不因讀取 `AGENTS.md` 取得總管權限**） | 禁止執行 MyVault Git 操作 |
| **受派遣 Worker** | 依主控委派範圍與共用協作護欄執行 | 依任務需要 | 預設禁止修改 MyVault 規劃與進度文件 | 禁止 |
| **網頁版 Chat**（ChatGPT／Gemini） | 貼入精簡脈絡或透過支援的連線查閱 | 受限於貼入內容或平台 GitHub 整合權限 | 無法直接寫入本機 MyVault（產出交由專案 Agent 或總管整理） | 無 |

### 單一權威來源原則

- **集中於 MyVault**：私人規劃、開發進度、Roadmap、TODO、研究筆記、討論結論與跨專案知識。
- **保留於原專案 Repo**：希望公開的文件（如 `README.md`），以及須與程式碼 Git 版本綁定的規格文件（如公開 API／Schema 契約、與程式碼同版的設計紀錄）。
- **短期 Session Handoff**：若涉及未提交程式碼、工作樹或臨時任務狀態，可按需保留於原專案本機（`docs/private/HANDOFF.md`）。
- **不重複維護**：同一份資訊只在權威端維護最新狀態，另一端僅留簡短指標；展示層必須直接讀取權威 Markdown 文件，不得建立第二份人工維護的專案資料。

## 2. 定位方式、目錄結構與彈性 Roadmap

### MyVault 與專案定位

- **本機環境變數 `MY_VAULT_ROOT`**：於本機設定指向 MyVault 根目錄，讓各專案 Agent 無須每次開新 Session 重新詢問路徑（不在公開 MySkills Repository 硬編碼本機路徑）。
- **專案定位**：依專案 ID、Git Repo 資訊、`INDEX.md` 或 `overview.md` 中的 `repo` 欄位對應 `projects/<project>/`；不確定時先向使用者確認，不擅自建立重複專案目錄。

### 建議目錄結構與彈性 Roadmap

```text
<MY_VAULT_ROOT>/
├── AGENTS.md                 # 部署自 MySkills/MyVault/AGENTS.md（僅總管 Agent 適用全域權限）
├── HOME.md                   # 全域總覽入口（標準 Markdown）
├── INDEX.md                  # 輕量全域索引（專案清單與 knowledge 導覽）
├── PROFILE.md                # 個人背景、長期技術偏好與跨專案原則
├── projects/
│   ├── LargeProject/         # 中大型專案：拆分獨立里程碑文件
│   │   ├── overview.md       # 專案固定入口與導覽
│   │   ├── design.md         # 設計決策／架構（按需）
│   │   ├── references.md     # 參考專案與研究（按需）
│   │   └── roadmap/
│   │       ├── feature-a.md  # type: milestone（展示層可直接解析為卡片）
│   │       └── feature-b.md
│   └── SmallProject/         # 小型專案：單一 Roadmap 文件
│       ├── overview.md
│       └── roadmap.md
├── knowledge/                # 跨專案通用知識、架構決策與工具經驗
├── inbox/                    # 待整理的網頁 Chat 討論、靈感與未歸類研究
├── archive/                  # 已結案專案或過時文件歸檔區
├── templates/                # 部署自 MySkills/MyVault/templates/ 的精簡範本
└── .gitignore                # 排除暫存、OS 雜訊與本機私有狀態
```

- 細部 TODO 保留在對應功能或里程碑文件內，不為每個小任務建立獨立檔案。
- 不強制所有專案使用相同檔案數，亦不額外維護重複的看板資料。

## 3. Frontmatter、連結與兩層展示視圖

### 統一 YAML Frontmatter

- **專案入口 `overview.md`**：
  ```yaml
  ---
  type: project-overview
  project: <project-id>
  title: <專案名稱>
  status: active        # active | paused | archived
  stage: development    # planning | development | maintenance | archived
  updated: YYYY-MM-DD
  repo: <repo-url>
  ---
  ```
- **功能／里程碑 `roadmap/*.md`**：
  ```yaml
  ---
  type: milestone
  project: <project-id>
  title: <功能或里程碑名稱>
  status: planned       # planned | in-progress | done | paused
  order: 1
  ---
  ```
- **向下相容與精簡原則**：`title` 欄位用於統一呈現專案與里程碑標題，**既有缺少 `title` 的文件仍應視為有效**（展示層可回退至 H1 標題或檔名，不要求既有專案重新遷移）。不新增 `priority`、不強制 `next_step`、不加入無實質價值的進度百分比或預估工時，並**避免 Frontmatter 與正文重複維護同一項資訊**。
- **無歧義標準連結**：一律使用標準相對路徑 Markdown 連結（如 `[design.md](./design.md)`、`[feature-a.md](./roadmap/feature-a.md)`），不使用特定筆記軟體專屬嵌入語法或外掛語法，確保在 Web 前端、GitHub、各類 AI Agent 與可選 Markdown 編輯器下皆可直接解析。

### 兩層展示視圖設計（Phase 4 統一 Web 前端）

1. **全域專案總覽**：呈現所有專案標題、`status`、`stage` 與快速導航，不做跨專案優先順序排名。
2. **各專案詳細頁面**：呈現專案介紹與現況、依 `status` 分類與 `order` 排序的功能／里程碑卡片、Roadmap，以及 PRD、設計決策、參考專案與研究文件導航。

## 4. 部署與引用方式（MySkills 為權威來源）

1. **總管 Agent 規範**：將 `MyVault/AGENTS.md` 同步部署至本機 MyVault 根目錄 `AGENTS.md`。
2. **核心範本**：將 `MyVault/templates/*.md`（`project-overview.md`、`milestone.md`、`knowledge-note.md`）同步至 MyVault 的 `templates/`。
3. **本機環境變數**：於本機設定使用者環境變數 `MY_VAULT_ROOT=<本機 MyVault 路徑>`。
4. **各專案 Agent Skill**：執行 MySkills 根目錄 `install.ps1` 即可自動將 `shared/skills/project-context` 同步至 Codex 與 Antigravity 全域 Skills 目錄。
5. **後續更新**：規範或範本調整時先修改 MySkills `MyVault/` 再同步至本機 MyVault，保持單一權威來源。

## 5. 安全、遷移與工具限制

- **Phase 3 文件遷移安全（6 步驟）**：盤點分類 → 提出方案確認 → 寫入 MyVault → 驗證需求／決策／進度／研究完整性 → **確認已有可復原備份或 MyVault 已完成 Git 保存**（留意原 `.gitignore` 忽略檔刪除後無法從原專案 Git 歷史復原）→ 再依授權清理原專案冗餘文件，最終同一資訊只留一份權威來源。
- **MyVault Git 安全**：敏感資訊檢查須涵蓋 **untracked、staged、unstaged 檔案與未推送 commits**；每次推送前須確認遠端 Repo 仍為 **Private**；安全處理本地未提交變更與遠端更新，避免多 Agent 同時改動同檔。
- **工具限制**：網頁版 Chat 無法直接寫入本機 MyVault 且 GitHub 存取受限，產出須經專案 Agent 核對程式碼現況後寫入；本機 Agent 跨工作區存取 MyVault 須透過平台原生權限／沙盒機制核准。

## 6. 建置 Roadmap

- **Phase 1**：Skill 與 Agent 規範建置（MySkills、`project-context`、`MyVault/` 權威規範與既有 Skills 相容整合）。
- **Phase 2**：MyVault 初始化與總管 Agent 建置（目錄、範本、`MY_VAULT_ROOT` 與私人 GitHub Repository）。
- **Phase 3**：各專案文件盤點、遷移與清理（依 6 步安全流程執行）。
- **Phase 4**：統一 Web 前端與專案視覺化介面（直讀權威 Markdown 與 Frontmatter，不建第二份專案資料）。
- **Phase 5**：自動同步、索引生成與文件檢查 CLI。
