# PROJECT.md — AI Document Center 專案總覽

> 專案主文件（總覽）。深入細節見 `docs/REQUIREMENTS.md`、`docs/ARCHITECTURE.md`、`docs/ROADMAP.md`、
> `docs/DECISIONS.md`、`CLAUDE.md`。
>
> ⭐ 最高優先：[`PRODUCT-CONSTITUTION.md`](PRODUCT-CONSTITUTION.md)（產品憲章，衝突以其為準）。

## 1. 專案狀態
- 階段：**V0 地基完成** → 等 Decision Board 回覆後啟動 **Milestone 1**
- 開發環境：Flutter 3.44.8 ✅ · Android Studio 安裝中 · iOS 需 Mac（後續）
- 版控：`main` 分支

## 2. 產品定位
不是掃描器，而是「**第二核心系統**」：拍一張照片，AI 自動修圖／OCR／命名／分類／同步。
- **北極星**：拍照後不用命名、不用分類、不用建資料夾、不用設定、不用按下一步 —— AI 全部完成。
- **管理對象**：貓咪文件、法院文件、契約、收據、身分證、健保卡、醫療文件、發票、行銷素材。
- **體感標竿**：Apple HIG + Material 3；參考 Notion / Google Photos / LINE 的極簡高級感。

## 3. 平台策略
Flutter 單一程式碼 → iOS + Android。Android 先行實機開發；iOS 後續於 Mac／Codemagic 編譯上架。
平台相依封裝於介面後，商業邏輯 100% 跨平台。

## 4. 里程碑地圖
| Milestone | 範圍 | 對應版本 |
|---|---|---|
| **M1（MVP）** | 設計系統＋首頁五入口＋掃描＋修圖＋OCR＋編輯/複製/分享＋存相簿＋本機歷史 | V1 ＋ OCR(V2 前置) |
| **M2** | AI 自動命名＋分類＋分類學習 | V2 |
| **M3** | Google Drive 雙向同步＋全文搜尋＋標籤＋收藏 | V3 |
| **M4** | AI 文件助手（摘要/問答/智慧搜尋） | V4 |

## 5. Milestone 1 詳細範圍（MVP）
**核心流程**：相機/選圖 → 自動偵測文件 → 自動裁切 → 透視修正 → 自動增強 → OCR（繁中+英數）
→ 高亮辨識文字 → 可編輯 → 一鍵複製 → 分享 → 存 JPG 到相簿 → 儲存掃描歷史（本機）。
**含**：Material 3 設計系統（色彩/字體/間距 tokens、Dark Mode、平板/橫向）；首頁五入口
（📷掃描 · 📁文件中心 · 🏷️分類管理 · ⭐收藏 · ⚙️設定，後三者 M1 先占位）；go_router 導覽；Riverpod 狀態。
**界線（不在 M1）**：去手指/去鍵盤/去背景（裝置端不可靠，列後續雲端輔助）；命名/分類/雲端同步（M2/M3）。

## 6. 需求重點
- 輸出一律 **JPG 最高畫質**，不做 PDF。
- 色彩：**彩色（預設）** / 灰階 / 黑白。
- 分享：LINE/Messenger/FB/IG/Threads/Email/AirDrop/複製（系統原生分享面板）。
- OCR：ML Kit 裝置端（繁中+英數），高亮＋可編輯＋複製。
- 完整功能規格見 `docs/REQUIREMENTS.md`。

## 7. 技術棧（定案）
Flutter Stable · Material 3 · Riverpod(+generator) · go_router ·
google_mlkit_document_scanner(Android)/VisionKit(iOS) · google_mlkit_text_recognition ·
image · permission_handler · Hive CE · path_provider · share_plus · file_picker ·
flutter_launcher_icons · flutter_native_splash · logger · freezed · json_serializable · build_runner。
最低版本 Android 24 / iOS 13。理由與備選見 `docs/DECISIONS.md`。

## 8. 架構（摘要）
Clean Architecture + Feature-First + Repository + DI。
```
lib/
  app/       # router, theme（設計系統）
  core/      # error, services 抽象, widgets, utils, constants
  features/<feature>/{domain, data, presentation}
```
相依單向 `presentation → domain ← data`；domain 純 Dart 零依賴；平台相依只在 `core/services` 實作。
細節見 `docs/ARCHITECTURE.md`。

## 9. 工程標準 & DoD
SOLID、無 God Class、無 >500 行檔、無 Magic Number/Hard Code、全程註解、Unit+Widget 測試。
**DoD**：可執行 · 無 Warning · 無 Error · 已測試 · 已 Commit · 已更新文件 · UI 完成 · Android/iOS 正常。

## 10. Decision Board（待回覆）
D1 App 名稱/bundle id · D2 V1 含 OCR · D3 商業模式 · D4 隱私/當機回報 · D5 上架帳號時機。
建議與選項見 `docs/DECISIONS.md`。**回覆後即啟動 M1，中途不打斷，完成才回報。**

## 11. 下一步
1. 你回覆 Decision Board（可「全部同意」）。
2. 你裝好 Android Studio（Step 2）。
3. 我 `flutter create` → 套架構 → 設計系統 → 首頁 → 掃描 → OCR … 一路做完 **M1** → 回報。
