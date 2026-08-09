# 端對端冒煙測試（Web）

以真實 Chromium（Playwright）驗證整條掃描 → OCR → 儲存 → 持久化流程，
特別是 **iOS Safari「掃描按鈕沒反應」** 的修復（filechooser 是否被觸發）。

## 執行
```bash
# 1) 建置 web（本機測試用 base-href /；務必 --no-web-resources-cdn 以本地 CanvasKit）
flutter build web --base-href / --no-web-resources-cdn

# 2) 啟動本機伺服器
(cd build/web && python3 -m http.server 8099 &)

# 3) 安裝 Playwright 並執行
npm i -D playwright
node tool/e2e/e2e.mjs
```

- `nutrition-zh.png`：繁體中文營養/成分測試圖（含中文、數字、mg、%、地址、電話）。
- 全部資產同源自我託管，測試**不需外網**。
- 可用 `BASE_URL` 覆寫預設網址。

驗證項目與結果見 [`../../docs/checklists/scan-ocr.md`](../../docs/checklists/scan-ocr.md)。
