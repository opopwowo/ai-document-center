# 架構（Architecture）

**Clean Architecture + Modular**。每個功能為獨立 feature 模組，內部分三層；跨平台程式碼純淨，
平台相依實作隔離於 data 層。

## 目錄結構
```
lib/
  main.dart                  # 進入點：初始化 DI、主題、路由
  app/
    app.dart                 # MaterialApp.router、主題注入
    router/                  # 路由表（go_router）
    theme/                   # 設計系統：色彩/字體/間距/元件樣式（HIG + M3）
  core/                      # 跨模組共用（不含任一功能的商業邏輯）
    error/                   # Failure / Exception
    usecase/                 # UseCase 基底介面
    utils/  constants/       # 工具、全域常數
    widgets/                 # 共用 UI 元件
    services/                # 跨平台抽象「介面」+ 平台實作（相機/檔案/分享/相簿）
  features/
    scan/                    # V1
      domain/                # entities、repositories(抽象)、usecases（純 Dart，零依賴）
      data/                  # models、datasources、repositories(實作)
      presentation/          # pages、widgets、state(controller/provider)
    document_center/  categories/  favorites/  settings/
    # V2+: ocr/ naming/ classification/    V3+: sync/ search/ tags/    V4+: assistant/
```

## 相依規則（單向）
`presentation → domain ← data`。
- `domain` 純 Dart、**不依賴 Flutter/平台/套件**。
- `data` 實作 `domain` 的 repository 介面；平台相依只在此。
- **feature 之間不互相 import 內部**；共用只透過 `core` 或明確的 domain 契約。
- ⚠️ 平台相依（相機/相簿/分享…）一律藏在 `core/services` 介面後 → 滿足「不寫 Android 專屬邏輯」。

## 待確認決策（未經確認不落地）
| # | 主題 | 建議 | 優點 | 備選 / 取捨 |
|---|------|------|------|------|
| 1 | 狀態管理 / DI | **Riverpod v2** | 編譯期安全、易測試、樣板少、契合模組化 | Bloc（結構更嚴謹但樣板多）|
| 2 | 路由 | **go_router** | 官方、宣告式、深連結（未來分享/開啟）就緒 | auto_route |
| 3 | 文件掃描套件 | **cunning_document_scanner** | 直接封裝 iOS VisionKit + Android ML Kit，原生品質、程式少 | 直接接 ML Kit + VisionKit（可客製 UI 但工作量大）|
| 4 | 影像處理 | **image** 套件（於 isolate 執行）| 純 Dart、彩色/灰階/黑白/JPEG 畫質可控 | 平台原生濾鏡 |
| 5 | 存相簿 / 分享 / 權限 | **gal** / **share_plus** / **permission_handler** | 維護良好、雙平台 | image_gallery_saver 等 |
| 6 | 套件 ID（bundle id）| **cc.lovecat.aidocs**（沿用你擁有的網域）| 全球唯一、可信 | com.opopwowo.aidocs |
| 7 | 最低版本 | Android **minSdk 24**、iOS **13**（VisionKit 需求）| 覆蓋率高、相容掃描 API | 視套件再校正 |

> 以上皆為「建議」，**等你點頭再寫入 pubspec / 設定**。

## 測試策略
- **unit**：domain（entities/usecases）、data（repository 邏輯）。
- **widget**：presentation 關鍵頁面。
- **integration**：V1 掃描→修圖→存檔→分享 全流程（Android 實機）。
- 每功能對應 `docs/checklists/<feature>.md`，驗證 Android／iPhone 一致。

## CI / iOS（後續）
Android 先行；iOS 之後以 **Mac 或 Codemagic** 建置與上架。金鑰與憑證不進版控（見 `.gitignore`）。
