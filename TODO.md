# TODO

## Milestone 1 — MVP（Web 已完成，見 `docs/checklists/scan-ocr.md`）
- [x] 模組化架構骨架（app / core / features）
- [x] Material 3 設計系統（色彩/字體/間距 tokens、Dark Mode）
- [x] 首頁 + go_router 導覽 + Riverpod 基礎
- [x] **修復掃描按鈕**（iOS Safari 手勢）→ 開啟相機／相簿
- [x] 影像最佳化（EXIF 旋轉 / 壓縮 / 彩色顯示圖 + 縮圖 + 另存 OCR 增強圖）
- [x] **免費本機 OCR**（Tesseract.js 繁中+英數，自我託管、圖片不上傳）+ 進度 / 信心值 / 可編輯 / 一鍵複製 / 重新辨識
- [x] 本機文件庫（Hive CE → IndexedDB）：列表 / 詳情 / 編輯 / 刪除 / 持久化
- [x] PWA / 離線（本地 CanvasKit、中文化 manifest）
- [x] Unit + Widget 測試；`flutter analyze` 0 warning / 0 error；真實 Chromium 端對端測試
- [x] 更新 README / CHANGELOG / TODO；CI/CD 自動部署到 GitHub Pages

## 接下來
- [ ] 分享（share_plus）+ 存相簿（原生 JPG 最高畫質）
- [ ] 原生掃描：`google_mlkit_document_scanner`（Android）/ VisionKit（iOS）
- [ ] 原生 OCR：`google_mlkit_text_recognition`（同 `OcrService` 介面）
- [ ] 離線中文字形：內嵌 CJK 子集字型（免依賴 gstatic Noto）
- [ ] 打 Tag `v1.0.0`

## 之後
- [ ] M2 命名/分類/學習 · M3 Drive 同步/搜尋/標籤/收藏 · M4 AI 助手
- [ ] iOS：Mac/Codemagic 打包測試
- [ ] 使用者回覆 Decision Board 剩餘項；安裝 Android Studio 完成 Android toolchain
