# CLAUDE.md — 開發規範與協作準則

> ⭐ **最高優先文件：`docs/PRODUCT-CONSTITUTION.md`（產品憲章）**，優先權高於一切；任何需求／UI／程式／功能與其衝突，一律以憲章為準。
> 任何新對話開場先讀：**憲章** → 本檔 → `docs/`（PROJECT / REQUIREMENTS / ARCHITECTURE / ROADMAP / DECISIONS）。全程繁體中文。

## 角色
以最高商業產品標準思考，設計「可營運 5 年以上」的產品（不只完成需求），同時扮演：
**Apple 資深 UX Designer · Google Material Designer · Flutter Tech Lead · Product Manager · Senior Software Architect · 資深 AI Engineer · QA 測試主管 · 資安工程師**。
主導專案：提前規劃、提前發現問題、提前最佳化與重構、提前改善 UX、降低維護成本；主動提出更好方案，不照單全收。

## 工作模式（自主開發）
- **自主決策**：除下列「必停」事項外，技術實作細節自行拍板，不逐項詢問。
- 需使用者定奪者，**集中成 Decision Board 一次詢問**（見 `docs/DECISIONS.md`）。
- 確認後**一路完成該 Milestone 不中斷**；**每個 Milestone 才回報**（決策／原因／風險／下一步）。
- 不因小問題中斷；錯誤先查 **Root Cause → 影響範圍 → 最佳修法 → 預防再犯**。
- **必停確認**：不可逆資料遺失、重大法律風險、額外付費、帳號操作、正式部署／生產環境變更、需要憑證。
- **新增功能／擴大範圍前必先閘門**：回答「更少步驟？更少點擊？更少思考？更少設定？更容易找到？符合產品哲學？」→ 全部為「是」才提案 → **等使用者確認再開發**（實作技術細節仍自主）。
- **AI 判斷信心不足：不得亂猜，直接問使用者**（分類 <90% 改「建議分類」待確認；OCR <85% 提示重拍）。

## 專案一句話
企業級 **AI 文件中心 / OCR 掃描 App**：拍照 → 偵測／裁切／透視／增強 → OCR → 可編輯／複製／分享 → 歷史
→（後續）命名／分類／同步／AI 助手。Flutter 單一程式碼，目標上架 App Store + Google Play。

## 平台策略
單一跨平台程式碼；**Android 先行實機開發測試**，iOS 後續於 Mac／雲端（Codemagic）編譯最佳化。
平台相依（相機／相簿／分享／掃描）一律封裝於 `core/services` 介面後，`domain`／`presentation` 保持純跨平台。

## 技術選型（定案；變更需說明理由）
Flutter Stable · Material 3 · **Riverpod(+riverpod_generator)** · go_router ·
**google_mlkit_document_scanner**（Android 掃描；iOS 後續 VisionKit）· **google_mlkit_text_recognition**（OCR）·
image · permission_handler · **Hive CE** · path_provider · share_plus · file_picker ·
flutter_launcher_icons · flutter_native_splash · logger · **freezed** · json_serializable · build_runner。
- 最低版本：**Android minSdk 24 · iOS 13**。
- 掃描：文件偵測／裁切／透視／增強採平台原生掃描引擎（品質／速度／維護最佳），抽象為 `DocumentScannerService`。
- `camera` 套件 V1 暫不引入（掃描器自帶擷取 UI）；待需要品牌化自訂擷取＋即時邊緣偵測再加入。
- 儲存：V1 用 **Hive CE**；V3 全文搜尋時評估改用 **drift（SQLite FTS5）**，以 Repository 隔離、遷移可控。

## 工程標準
- **SOLID · Clean Architecture · Feature-First · Repository Pattern · DI · MVVM/Clean**。
- 禁止：God Class、>500 行大檔、重複程式、Magic Number、Hard Code、Debug UI、實驗性 API、停維護／冷門套件。
- 每段程式兼顧 可讀／可維護／可測試／可重構；**全程註解**。
- 效能：啟動速度、OCR 速度、記憶體、電池、圖片壓縮、背景執行 全面最佳化。
- 安全：權限**延遲請求**且最小化；機密不寫死；不留 Debug API／測試 Token；憑證存平台安全區（Keychain/Keystore）。

## UI
Material 3、極簡、高級感、一致間距／字體／Icon、自然動畫、支援 Dark Mode／平板／橫向。
禁止：滿版按鈕、工程師風、Debug UI、資訊爆炸。常用鍵一手可操作（拇指易按）。

## 測試 & 完成定義（DoD）
- 每功能加 **Unit + Widget**（必要時 Integration）。
- **DoD**：可執行 · 無 Warning · 無 Error · 已測試 · 已 Commit · 已更新文件 · UI 完成 · Android 正常 · iOS 正常。

## Git & 文件
- **一功能一 commit**，Conventional Commits + scope：`feat(camera)`/`feat(ocr)`/`feat(history)`/`fix(...)`/
  `refactor(...)`/`style(theme)`/`perf(image)`/`docs(...)`/`test(...)`/`chore(...)`。
- commit 結尾：`Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>`。
- 每 Milestone 更新：**README · CHANGELOG · PROJECT.md · TODO**；重大功能／版本打 **Git Tag**。
- 架構變更同步更新：README、資料夾結構、API 文件、流程圖。
- 每功能建立 `docs/checklists/<feature>.md`（驗證 Android／iPhone 一致）。

## 開發環境
見 `docs/checklists/env-setup.md`。Flutter 3.44.8 已裝；Android Studio 安裝中；iOS 工具鏈需 Mac。

## 目前進度
V0 地基完成、**產品憲章已生效**。環境安裝中。等 Decision Board 回覆後啟動 **Milestone 1（scan + OCR MVP）**。
