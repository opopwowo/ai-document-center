# 驗證清單 — 掃描 + 本機 OCR（Milestone 1，Web）

> 對應憲章「每功能建立 checklist」。以下於真實 Chromium（Playwright）端對端與單元測試驗證。

## 根因與修復
- **症狀**：iPhone Safari 按「掃描文件」沒反應。
- **根因**：擷取流程先 `await showModalBottomSheet` 再呼叫 image_picker → `<input>.click()`
  已脫離使用者手勢（transient activation），iOS Safari 靜默忽略 → 檔案選取器不開。
- **修復**：web 改用自製 `WebImageCaptureService`（`package:web`），於選單選項的點擊事件內
  **同步**建立 input 並 `click()`（回傳 Future 之前完成），click() 落在手勢堆疊內。

## 技術重點
- OCR：**Tesseract.js**（`chi_tra`+`eng`，best_int 精簡模型），js_interop 橋接，**本機執行、圖片不上傳**。
- 資產**自我託管**（`web/tesseract`、`web/tessdata`），無第三方 CDN；`--no-web-resources-cdn` 使 CanvasKit 亦本地化。
- 影像：`image` 套件做 EXIF 旋轉／壓縮；**原圖與 OCR 增強圖分離、不覆蓋原圖**。
- 儲存：Hive CE（web = **IndexedDB**），metadata + 影像位元組；離線與重開後仍在。

## 自我測試結果（e2e.mjs，全部通過 ✅）
- [x] 點擊「掃描文件」→ 出現來源選單（拍攝／從照片選擇／取消）
- [x] ★ 點選項**開啟檔案選取器**（filechooser 觸發＝手勢 bug 已修復；iPhone 可拍照／選相簿）
- [x] 圖片可預覽（彩色原圖）
- [x] 影像方向修正（EXIF `bakeOrientation`；單元測試涵蓋縮放/不放大/解碼失敗）
- [x] OCR 有進度（階段中文化 + 百分比 + 進度條）
- [x] **繁體中文可辨識**（多重營養／維生素／鋅／鈣／成分／地址／電話）
- [x] 英文與數字可辨識（500mg、20mg、100%、0912-345-678）
- [x] OCR 結果可編輯（TextField）、可複製（Clipboard）、可重新辨識
- [x] 可儲存 → 回到首頁、文件出現在列表（縮圖 + 名稱 + 時間）
- [x] **關閉/重新載入後文件仍存在**（IndexedDB 持久化）
- [x] 詳情頁：查看原圖 / 編輯 / 複製 / 重新辨識 / 刪除
- [x] `flutter analyze` 0 warning / 0 error；`flutter test` 全綠
- [x] 無未捕捉的 JS 例外

## 錯誤處理（使用者看得懂的中文提示）
- 影像無法解碼 → 「這張圖片無法讀取，請改拍一張或選擇其他照片。」
- OCR 資源載入失敗 → 「無法載入 OCR 資源，請確認網路連線後再試。」
- OCR 文字不清 → 「這張圖片文字不夠清楚，可以重新拍攝或重新選擇圖片。」
- 信心 < 85% → 顯示「建議重新拍攝」提示（憲章第 7 條）。
- 平台不支援 → 「請改用最新版 Safari 或 Chrome。」

## 已知限制 / 後續
- 首次線上使用會由 gstatic 下載中文字型（Noto Sans TC）供 CanvasKit 繪字；離線首載中文字形
  之後可用「內嵌 CJK 子集字型」強化（資料本身離線可讀）。
- 原生（Android/iOS）OCR 待接 ML Kit（同 `OcrService` 介面，上層不需改）。

## 如何本機重測
```bash
flutter build web --base-href / --no-web-resources-cdn
(cd build/web && python3 -m http.server 8099 &)
npm i -D playwright && node tool/e2e/e2e.mjs   # 測試圖已附於 tool/e2e/nutrition-zh.png
```
詳見 [`../../tool/e2e/README.md`](../../tool/e2e/README.md)。
