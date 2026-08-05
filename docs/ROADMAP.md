# 開發 Roadmap

原則：**分版本交付，每個版本都能直接執行測試**；不一次寫完整個專案。
每版完成定義（DoD）皆含：功能可跑、Checklist 通過（Android／iPhone 一致）、Release Note、Git Tag。

---

## V0 — 專案地基（進行中）
- [x] 專案資料夾 + Git（main）
- [x] 規範與架構文件（README / CLAUDE / REQUIREMENTS / ARCHITECTURE / ROADMAP）
- [ ] 開發環境安裝（Flutter / Android Studio / SDK / JDK / 實機）
- [ ] `flutter create` + 套入模組化架構骨架
- [ ] 設計系統（主題：色彩／字體／間距，Apple HIG + Material 3）
- [ ] 首頁五入口骨架（掃描 · 文件中心 · 分類管理 · 收藏 · 設定）

## V1 — 掃描 · AI 修圖 · JPG · 存相簿 · 分享
目標：做到**接近 Apple 原生 App 的完成度**。
- 相機掃描 / 從相簿選取
- AI 修圖（平台原生引擎）：文件偵測、裁切、拉正、透視校正、增強、去陰影
- 色彩模式：**彩色（預設）** · 灰階 · 黑白
- 輸出 **JPG（最高畫質）**，**不做 PDF**
- 一鍵存入相簿
- 一鍵分享（LINE / Messenger / Facebook / Instagram / Threads / Email / AirDrop / 複製）— 走系統分享面板
- **DoD**：Android 實機跑通、Checklist、Release Note、Tag `v1.0.0`
- ⚠️ 範圍界線：「去手指／去鍵盤／去背景／去桌面」**不在 V1**（裝置端無法可靠達成，列為後續雲端輔助）

## V2 — OCR · AI 命名 · AI 自動分類
- OCR（ML Kit，支援繁中）：標題／姓名／日期／電話／地址／公司／法院／診所／關鍵字
- AI 自動命名（禁止 IMG001／Scan 這類名稱）
- AI 自動分類（預設分類只有「📁 其他」，其餘由使用者建立；AI 學習使用者的分類規則）
- 法院分類：辨識當事人姓名並分群（辨識不到 → 「未辨識姓名」）
- **DoD**：Checklist、Release Note、Tag `v2.0.0`
- 註：AI 命名／分類需 LLM（見 ARCHITECTURE 待確認決策），涉及 API 金鑰與費用

## V3 — Google Drive 雙向同步 · 全文搜尋 · 標籤 · 收藏
- Google 登入；Drive 雙向同步（新增／修改／刪除即時同步、離線暫存、復網自動同步）
- 同步內容：原始 JPG／修圖 JPG／OCR 文字／分類／標籤／日期／收藏／搜尋索引
- Drive 目錄結構：`AI Document Center/{文件, 分類, 收藏, 備份}`（AI 自動管理）
- 全文搜尋（OCR 全文）；AI 自動標籤；收藏；每日自動備份；換機一鍵還原
- 可選同步至 Google Photos（保原始畫質）
- **DoD**：Checklist、Release Note、Tag `v3.0.0`

## V4 — AI 文件助手
- AI 摘要 · AI 問答 · AI 找文件／找契約 · 關聯（貓咪／法院案件／客戶）· 智慧／對話式搜尋
- **DoD**：Checklist、Release Note、Tag `v4.0.0`
- 註：V1–V3 已預留架構，V4 功能屆時「開啟」而非重構

---

## 效能目標（持續驗證）
拍照後 **3–5 秒**完成：修圖 → OCR → 分類 → 命名 → 建標籤 → 存相簿 → 同步。
（V2 起 OCR／分類延遲取決於所選模型與端點；必要時採用裝置端模型或快速模型。）
