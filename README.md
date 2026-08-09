# AI Document Center

> 企業級 AI 文件中心 — 拍一張照片，AI 自動修圖、命名、分類、同步。
> 跨平台（iOS + Android，Flutter），目標正式上架 **App Store** 與 **Google Play**。
>
> ⭐ **最高優先：[`docs/PRODUCT-CONSTITUTION.md`](docs/PRODUCT-CONSTITUTION.md)（產品憲章）** — 優先權高於一切，衝突以其為準。

這不是掃描器 App，而是「第二核心系統」：未來管理貓咪文件、法院文件、契約、收據、身分證、
健保卡、醫療文件、發票、行銷素材等所有重要文件。

---

## 目前狀態
- **階段**：`V1 MVP（Web）已完成` — 掃描 → 影像最佳化 → **免費本機 OCR（Tesseract.js 繁中+英數）**
  → 可編輯/複製/重新辨識 → 存本機文件庫（IndexedDB）→ 重開仍在。
- **平台策略**：程式碼 100% 跨平台；Web 先行上線並實測（iPhone Safari），
  原生（Android/iOS）掃描與 OCR 於後續里程碑接 ML Kit / VisionKit。
- **驗證**：`flutter analyze` 0 警告、`flutter test` 全綠、真實 Chromium 端對端測試通過
  （見 [`docs/checklists/scan-ocr.md`](docs/checklists/scan-ocr.md)）。

## 部署（GitHub Pages）
推送到 `main` 由 [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) 自動建置並部署到 `gh-pages`：
```bash
flutter build web --release --base-href /ai-document-center/ --no-web-resources-cdn
```
`--no-web-resources-cdn` 讓 CanvasKit 由自家網站提供（不依賴 gstatic、可離線、對台灣/中國更穩）。

## 版本藍圖（詳見 [`docs/ROADMAP.md`](docs/ROADMAP.md)）
| 版本 | 範圍 |
|------|------|
| **V1** | 掃描 · AI 修圖 · JPG · 存相簿 · 分享 |
| **V2** | OCR · AI 命名 · AI 自動分類 |
| **V3** | Google Drive 雙向同步 · 全文搜尋 · 標籤 · 收藏 |
| **V4** | AI 文件助手（摘要 · 問答 · 智慧搜尋） |

## 文件索引
- [`docs/REQUIREMENTS.md`](docs/REQUIREMENTS.md) — 完整需求規格（功能／UI／安全）
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — Clean + Modular 架構、套件選型、**待確認決策**
- [`docs/ROADMAP.md`](docs/ROADMAP.md) — 版本規劃與各版完成定義（DoD）
- [`CLAUDE.md`](CLAUDE.md) — 開發規範與協作準則（任何新對話請先讀此檔）

## 如何執行（Flutter 安裝後補完）
```bash
flutter pub get
flutter run          # 接上 Android 實機（開啟 USB 偵錯）
```
