# 決策紀錄（Decisions）

## A. 已定案技術決策（Tech Lead 自主；符合「成熟／高維護／企業級」原則）
1. **掃描引擎**：`google_mlkit_document_scanner`（Android，Google 官方維護，內建偵測／裁切／透視／增強）
   ＋ iOS 後續以 **VisionKit** 實作同一 `DocumentScannerService` 介面。理由：原生品質＋速度＋官方長期維護。
2. **`camera` 套件 V1 不引入**：掃描器自帶擷取 UI；待做品牌化自訂擷取＋即時邊緣偵測再加。
3. **狀態管理／DI**：Riverpod + `riverpod_generator`（與 freezed/build_runner 一致的 codegen、編譯期安全）。
4. **本機儲存**：V1 **Hive CE**（歷史／設定）；V3 全文搜尋時評估 **drift(SQLite FTS5)**，Repository 隔離、遷移可控。
5. **最低版本**：Android minSdk 24 · iOS 13。路由 go_router；模型 freezed + json_serializable；日誌 logger。

## B. Decision Board — ✅ 已全部同意（2026-08-06）
**解析結果**：
- **D1**：先用工作名「AI Document Center」；applicationId/bundleId＝`cc.lovecat.docscan`（上架前可再改名，含 icon/splash/store 名）。
- **D2**：V1(MVP) 含 OCR（掃描→修圖→OCR→編輯/複製/分享→存相簿→本機歷史）。
- **D3**：V1 免費；架構預留 freemium（雲端同步／AI 助手／無限歷史／批次＝未來 Pro）。
- **D4**：裝置端優先、V1 無廣告無追蹤；加 **Sentry 匿名當機回報**；雲端功能 opt-in。
- **D5**：接近可發布再開帳號（Play US$25、Apple US$99/年、iOS 需 Mac/Codemagic）。

_原始選項與建議如下表保留：_
| # | 決策 | 選項 | Tech Lead 建議 |
|---|------|------|----------------|
| **D1** | App 正式名稱 & applicationId/bundleId | 你命名 | 名稱＝___；ID＝`cc.lovecat.docscan`（沿用你的網域）。想衝進度可先用工作名，日後上架前我再改 |
| **D2** | V1(MVP) 是否含 OCR | 是／否 | **是**：掃描→偵測/裁切/透視/增強→OCR(繁中+英數)→高亮/可編輯→複製→分享→存相簿→本機歷史 |
| **D3** | 商業模式 | 免費／freemium／一次性付費／含廣告 | **V1 免費**，架構預留 freemium（雲端同步、AI 助手、無限歷史、批次＝未來 Pro）|
| **D4** | 隱私 & 當機回報 | — | **裝置端優先**（OCR 不外傳、無帳號、V1 無廣告無追蹤）；加 **Sentry 匿名當機回報**；雲端功能 opt-in |
| **D5** | 上架帳號/成本時機 | 現在／接近發布 | **接近發布再開**（Play US$25 一次、Apple US$99/年、iOS 需 Mac 或 Codemagic）|

## C. 提前告知（未來里程碑的成本／法律）
- 上架帳號費用、iOS 打包環境、隱私政策（V3 Drive／V4 AI 需要）、V4 LLM API 費用（屆時選型）。
