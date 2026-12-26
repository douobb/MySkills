# Obsidian 個人知識中樞整合方案

本目錄為 **Obsidian 個人知識與專案管理中樞** 在 MySkills 中的權威設定來源，集中管理總管 Agent 規範、Vault 架構與核心 Markdown 範本。

## 1. 整體架構與分工

本方案以「**Obsidian + 標準 Markdown + 私人 GitHub Repository**」為單一私人知識中樞，整合多平台 AI 工具：

| 參與角色 | 使用方式 | 讀取權限 | 寫入權限 | Git 操作 |
|---|---|---|---|---|
| **Obsidian 總管 Agent** | 開啟 Vault 工作區，載入根目錄 `AGENTS.md` | 整個 Vault | 整個 Vault | 唯一負責檢查敏感資訊與同步私人 Repo |
| **各專案 Agent**（Codex／Antigravity／Orca） | 按需載入共用 `project-context` Skill | 按需讀取整個 Vault（禁止整庫盲掃） | 僅限自身 `projects/<project>/` | 禁止執行 Vault Git 操作 |
| **網頁版 Chat**（ChatGPT／Gemini） | 人工貼入精簡脈絡或透過支援的連線查閱 | 受限於貼入內容或平台 GitHub 整合權限 | 無法直接寫入本機 Vault（產出交由專案 Agent 或總管整理） | 無 |

### 單一權威來源原則

- **集中於 Vault**：私人規劃、開發進度、TODO、研究筆記、討論結論與跨專案知識。
- **保留於原專案 Repo**：希望公開的文件（如 `README.md`），以及須與程式碼 Git 版本綁定的規格文件（如公開 API／Schema 契約、與程式碼同版的設計紀錄）。
- **不重複維護**：同一份資訊只在權威端維護最新狀態，另一端僅留簡短指標。

## 2. 建議 Vault 目錄結構

```text
<VaultRoot>/
├── AGENTS.md            # 部署自 MySkills/Obsidian/AGENTS.md（總管 Agent 規範）
├── HOME.md              # Obsidian 視覺化首頁與 Bases 看板入口（Phase 4 完善）
├── INDEX.md             # 全域導覽索引（專案清單、狀態與 knowledge 索引）
├── PROFILE.md           # 個人背景、長期技術偏好與跨專案原則
├── projects/
│   └── <project>/
│       ├── overview.md  # 每個專案的固定入口（最新狀態、決策與檔案導覽）
│       └── ...          # 依專案實際規模拆分（如 plan.md、architecture.md 等）
├── knowledge/           # 跨專案通用知識、架構決策與工具經驗
├── inbox/               # 暫存待整理的網頁 Chat 討論、靈感與未歸類研究
├── archive/             # 已結案專案或過時文件的歸檔區
├── templates/           # 部署自 MySkills/Obsidian/templates/ 的標準範本
└── .gitignore           # 排除暫存、OS 雜訊與敏感本機檔案
```

## 3. 格式與命名慣例

- **標準 Markdown + 精簡 YAML Frontmatter**：所有核心筆記建議包含 `type`、`status`、`updated`、`tags`（專案筆記另加 `project`），兼顧 Obsidian Bases 查詢、純文字閱讀與未來 CLI 檢查。
- **狀態導向而非流水帳**：維護「最新狀態 + 必要決策原因」，避免累積重複的每日日誌。
- **專案入口固定**：每個專案必有 `projects/<project>/overview.md`，但不強制限制為兩份檔案，依專案規模自然拆分。
- **嚴禁敏感資訊**：不寫入任何憑證、Token、API Key、帳密或非必要個資。

## 4. 部署與引用方式（MySkills 為權威來源）

MySkills 中的 `Obsidian/` 是規範與範本的權威來源，不包含本機絕對路徑或私人內容：

1. **總管 Agent 規範**：將 `Obsidian/AGENTS.md` 複製至本機 Vault 根目錄 `AGENTS.md`（若同時在 Antigravity 開啟 Vault 並希望自動套用，可依當時平台支援度以 `AGENTS.md` 為主或另行確認是否需專案規則檔）。
2. **核心範本**：按需將 `Obsidian/templates/*.md` 複製至 Vault 的 `templates/`（目前包含 `project-overview.md`、`project-plan.md`、`knowledge-note.md`）。
3. **各專案 Agent Skill**：執行 MySkills 根目錄 `install.ps1` 時，`shared/skills/project-context` 會自動同步至 Codex 與 Antigravity 的全域 Skills 目錄，無須額外設定。
4. **後續更新**：若調整總管規範或範本，先修改 MySkills 的 `Obsidian/` 再同步至 Vault，保持單一權威來源。

## 5. 工具限制與實務注意事項

- **網頁版 Chat 限制**：ChatGPT／Gemini 網頁版通常無法直接寫入本機 Vault，且存取私人 GitHub Repository 常受限於授權範圍、分支同步延遲或單次上下文上限。因此應保持 `INDEX.md`、`PROFILE.md` 與 `overview.md` 精簡，並將網頁 Chat 產出交由專案 Agent（透過 `project-context`）核對程式碼現況後再寫入 Vault。
- **本機 Agent 工作區與沙盒權限**：各專案 Agent 開啟專案 Repo 時，存取 Vault 屬於跨工作區操作，可能觸發平台沙盒或目錄存取確認；須透過平台原生權限機制申請最小必要存取，不繞過安全限制。

## 6. 建置 Roadmap

- **Phase 1（已完成架構調整）**：於 MySkills 新增 `project-context` 共用 Skill、`Obsidian/` 專屬目錄與範本，並整合現有協作規範。
- **Phase 2（下一步）**：啟動 Obsidian 總管 Agent，完成本機 Vault 初始化、目錄與範本部署，以及私人 GitHub Repository 綁定。
- **Phase 3**：由各專案主控 Agent 使用 `project-context` 盤點、精簡並遷移既有私人文件，驗證完整後移除冗餘文件與舊文件系統（如獨立的私人文件站台）。
- **Phase 4**：完善 `HOME.md` 首頁、Obsidian Bases 看板與日常查閱介面。
- **Phase 5**：建立輕量維護 CLI，提供 Git 同步、索引生成、Frontmatter 格式與安全檢查。
