# AI Document Center

> 企業級 AI 文件中心 — 拍一張照片，AI 自動修圖、命名、分類、同步。
> 跨平台（iOS + Android，Flutter），目標正式上架 **App Store** 與 **Google Play**。
>
> ⭐ **最高優先：[`docs/PRODUCT-CONSTITUTION.md`](docs/PRODUCT-CONSTITUTION.md)（產品憲章）** — 優先權高於一切，衝突以其為準。

這不是掃描器 App，而是「第二核心系統」：未來管理貓咪文件、法院文件、契約、收據、身分證、
健保卡、醫療文件、發票、行銷素材等所有重要文件。

---

## 目前狀態
- **階段**：`V0 — 專案地基建置中`（尚未產生 Flutter 骨架，等環境安裝完成後 `flutter create`）
- **平台策略**：Android 先行開發／實機測試（Windows 環境方便），程式碼 100% 跨平台，
  iOS 於 Mac／雲端（Codemagic）編譯與測試最佳化。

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
