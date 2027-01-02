---
name: project-context
description: 供各專案 Agent 連接個人 Markdown 知識庫（MyVault），負責透過 MY_VAULT_ROOT 定位知識庫與專案、開工按需讀取脈絡與跨專案知識、維護專案進度與彈性 Roadmap、整理網頁 Chat 結論，以及安全盤點與遷移既有文件；僅修改自身專案資料夾且不執行 MyVault Git 操作。
---

# 專案脈絡與個人知識庫協作

本 Skill 供各專案 Agent（獨立使用或主控協調）與個人 Markdown 知識庫（**MyVault**）協作，統一維護私人專案脈絡、進度與設計決策，並避免與原專案 Repository 重複維護。MyVault 採標準 Markdown 與 YAML Frontmatter，獨立於任何筆記軟體或前端展示層實作。

## MyVault 與專案定位

- **定位知識庫**：優先使用本機環境變數 `MY_VAULT_ROOT`（或當前對話已明確提供的 MyVault 路徑）；不在公開專案檔案或規範中硬編碼本機絕對路徑。
- **定位專案目錄**：依專案 ID、Git Repo 名稱／URL、既有 `INDEX.md` 或 `projects/<project>/overview.md` 中的 `repo` 欄位對應 `projects/<project>/`。
- **不確定先確認**：若 `MY_VAULT_ROOT` 未設定、環境無法存取，或無法確認專案對應目錄，先向使用者確認，**不擅自建立重複專案目錄**。

## 權限與存取邊界

- **按需讀取整個 MyVault**：原則上可讀取 MyVault 內相關檔案，但採漸進式按需載入，**禁止每次開工掃描或讀取整個知識庫**。
- **僅寫入自身專案目錄**：只允許建立與修改自身所屬的 `projects/<project>/`；禁止修改 `HOME.md`、`INDEX.md`、`PROFILE.md`、`knowledge/`、其他專案目錄、統一展示介面或 MyVault 系統設定。**各專案 Agent 不因讀取 MyVault 根目錄 `AGENTS.md` 而取得總管權限**（總管全域讀寫與 Git 同步權限僅屬於被指定為 MyVault 總管的 Agent）。若內容涉及跨專案知識或全域索引，先於自身專案整理並標註建議，交由 MyVault 總管 Agent 處理（僅於使用者明確指示時暫存至 `inbox/`）。
- **禁止 MyVault Git 操作**：不對 MyVault 執行 `git add`、`git commit`、`git push`、切分支或任何 Git 寫入指令；MyVault 屬於私人知識庫，其敏感資訊檢查與同步由總管 Agent 統一負責，不將原專案「禁止追蹤私人文件」的規則誤套用至 MyVault。
- **跨工作區存取與多 Agent 防衝突**：跨工作區存取 MyVault 須透過平台原生權限或沙盒核准申請，不得繞過限制。受派遣 Worker 仍須遵守本次任務範圍與共用協作護欄，未獲授權不得修改 MyVault 規劃與進度文件。避免多 Agent 同時修改相同文件；發現重疊或未預期異動時先停止並協調處理。

## 單一權威來源與安全底線

- **MyVault 負責**：長期專案規劃、進度、Roadmap、TODO、研究筆記、討論結論與跨專案知識（不重複保存 Orca 即時任務、Worker 狀態或 Session 細節）。
- **原專案 Repo 負責**：希望公開的文件、須與程式碼 Git 版本緊密綁定的技術契約（如公開 README、API／Schema 契約、與程式碼同版的 ADR），以及短期除錯、臨時報告與工作樹交接（留於原專案既有私有目錄）。
- **不重複維護**：同一資訊只保留一份權威來源，另一端僅留簡短指標；嚴禁寫入憑證、Token、API Key、密碼、私鑰或非必要個資，發現疑似機密時停止寫入並提醒使用者。

## 核心工作流程

### 1. 開工讀取脈絡（漸進載入）

1. 依前述規則定位 MyVault 與 `projects/<project>/`。
2. 優先讀取 `projects/<project>/overview.md`，掌握狀態、核心決策、Roadmap 入口與文件導覽。
3. 開工與技術研究時，按需依連結讀取專案內子文件（如 `roadmap.md`、`roadmap/*.md`、`design.md`、`references.md`），或透過 `INDEX.md`、`PROFILE.md` 定位特定 `knowledge/` 與他專案 `overview.md`；**既有研究、決策與工程經驗若原始證據與適用條件仍一致，優先直接重用，避免重複研究**。

### 2. 階段性更新專案進度、Roadmap 與工程經驗

- **及時更新狀態，低頻沉澱經驗**：已確認的重要設計決策、需求變更與完成驗收的里程碑應按需及時更新至 `overview.md` 與對應 Roadmap／設計文件；工程經驗與心得則採階段性、低頻整理（不強制每次實作新增心得或報告，不累積細碎任務流水帳，亦不重複保存 Orca 即時狀態）。
- **高價值經驗準則**：只保存能改變未來決策、避免重複錯誤或降低重複探索成本的知識；按需註記適用版本、環境、驗證證據、已知限制與不適用情境，區分已驗證結論、待確認假設與已失效經驗。同類知識優先更新或整併，版本／環境改變時再按需重新核對（不設繁瑣固定到期日）。
- **共用語言與術語一致**：對具專案特定術語、複雜領域模型或易產生歧義的核心概念，按需維護精簡且一致的術語定義，優先整併於既有設計文件、架構文件或 `overview.md` 等權威來源；不強制另建 `GLOSSARY.md`、ADR 或額外新檔（僅具獨立維護價值時考慮）。
- **彈性 Roadmap 結構**：小型專案使用單一 `roadmap.md`；中大型專案將有獨立管理價值的功能、階段或里程碑拆於 `roadmap/*.md`，細部 TODO 保留在對應文件內，不為每個小任務建獨立檔，也不額外維護重複的看板資料。

### 3. 整理網頁 Chat 研究與討論結論

- 提煉網頁版 Chat（ChatGPT、Gemini 等）轉入討論的核心問題、結論、取捨理由與待確認項，寫入 `projects/<project>/` 對應文件；跨專案通用結論標註建議交由總管 Agent 移入 `knowledge/`。
- 整理前須以本機程式碼與 MyVault 現況核對關鍵事實，標示待驗證假設，不盲信過時脈絡。

### 4. 安全盤點、精簡與遷移既有專案文件（Phase 3）

將既有專案的私人文件整併至 MyVault 時，嚴格依以下 6 步執行：

1. 盤點並分類原專案文件（遷移至 MyVault／保留於原 Repo／精簡整併／建議移除）。
2. 提出具體整併與遷移方案並取得使用者確認。
3. 寫入 MyVault 對應專案目錄 `projects/<project>/`。
4. 驗證有效需求、決策、進度與研究資訊完整性無遺失。
5. **確認已存在可復原備份，或 MyVault 已成功進行 Git 版本保存**（原本遭 `.gitignore` 忽略的私人文件一旦刪除，無法透過原專案 Git 歷史復原）。
6. 再依授權清理原專案冗餘文件與舊文件系統，確保同一項資訊只保留一份權威來源。

## Frontmatter 與格式慣例

- **標準 Markdown + 精簡 YAML Frontmatter**（不依賴特定筆記軟體語法、外掛或展示層實作細節）：
  - `overview.md` 欄位：`type: project-overview`、`project`、`title`、`status`（`active`／`paused`／`archived`）、`stage`（`planning`／`development`／`maintenance`／`archived`）、`updated`（`YYYY-MM-DD`）、`repo`。
  - 里程碑檔 `roadmap/*.md` 欄位：`type: milestone`、`project`、`title`、`status`（`planned`／`in-progress`／`done`／`paused`）、`order`（整數排序）。
  - **向下相容**：既有缺少 `title` 的文件仍視為有效，不為補欄位強制重寫無關舊檔。不新增 `priority`，不強制 `next_step`，不加入無實際價值的進度百分比或預估工時；**避免 Frontmatter 與正文重複維護同一項資訊**（如狀態與階段以 Frontmatter 為準，正文僅述最新摘要）。
- **無歧義標準連結**：一律使用標準相對路徑 Markdown 連結（如 `[design.md](./design.md)`、`[feature-a.md](./roadmap/feature-a.md)`），兼顧 Web 前端、GitHub、各類 AI Agent 與可選 Markdown 編輯器解析。
- 完成後簡要回報實際異動的 MyVault 檔案、主要更新摘要，以及需交由 MyVault 總管 Agent 處理的項目（如 MyVault Git 同步、更新 `INDEX.md` 或歸納至 `knowledge/`）。
