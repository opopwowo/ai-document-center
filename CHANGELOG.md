# Changelog

本專案遵循 [Keep a Changelog](https://keepachangelog.com/zh-TW/) 與 [Semantic Versioning](https://semver.org/lang/zh-TW/)。

## [Unreleased]

### Fixed
- **掃描按鈕在 iOS Safari「按了沒反應」**：根因為擷取流程在 `await` 選單之後才觸發
  `<input type=file>.click()`，已脫離使用者手勢（transient activation），Safari 靜默忽略。
  改為在選單選項的點擊事件內「同步」觸發擷取（自製 `WebImageCaptureService`，`package:web`），
  click() 落在手勢堆疊內，iPhone 即可正常開啟相機／相簿。

### Added（Milestone 1 — 掃描 + 本機 OCR MVP，Web）
- **免費本機 OCR**：Tesseract.js（`chi_tra` + `eng`，best_int 精簡模型）以 js_interop 橋接，
  **全程於裝置本機執行、圖片不上傳**；辨識進度、信心值、`< 85%` 建議重拍。
- **自我託管 OCR 資產**（`web/tesseract`、`web/tessdata`）：不依賴任何第三方 CDN，離線可用、
  對台灣/中國網路更穩定。
- **影像最佳化**（`image` 套件）：EXIF 自動旋轉、等比壓縮、保彩色顯示圖 + 縮圖 +
  **另存**灰階增強 OCR 圖（原圖不覆蓋，符合憲章第 8 條）。
- **掃描流程 UI**：來源選單（拍攝／從照片選擇）→ 預覽 → OCR 進度 → 可編輯／複製／重新辨識 → 儲存。
- **文件庫（IndexedDB via Hive CE）**：首頁縮圖卡片列表、詳情頁（查看／編輯／複製／重新辨識／刪除）；
  關閉重開仍在（持久化）。
- **PWA / 離線**：`--no-web-resources-cdn` 本地 CanvasKit、中文化 `manifest`／`index.html`。
- **CI/CD**：`.github/workflows/deploy.yml` 自動建置並部署到 GitHub Pages（gh-pages）。
- 測試：`image_processor`、`text_format` 單元測試 + 首頁 widget 測試；另有真實 Chromium 端對端冒煙測試腳本。

### 專案地基與規範（先前）
- `README`、`CLAUDE.md`、`docs/ROADMAP`、`docs/REQUIREMENTS`、`docs/ARCHITECTURE`、`docs/DECISIONS`
- `.gitattributes`、`docs/checklists/env-setup.md`、`docs/PROJECT.md`、`CHANGELOG.md`、`TODO.md`

### 備註 / 待改善
- 首次線上使用會下載中文字型（Flutter CanvasKit 由 gstatic 取 Noto Sans TC）；離線首載的中文字形
  顯示可於後續以「內嵌 CJK 子集字型」進一步強化（資料本身已存 IndexedDB、離線可讀）。
- 原生（Android/iOS）OCR 於後續里程碑改接 `google_mlkit_text_recognition`（同一 `OcrService` 介面）。
