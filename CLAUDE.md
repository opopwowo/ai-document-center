# CLAUDE.md — 開發規範與協作準則

> **任何新對話（新 Session）開場請先讀本檔 + `docs/` 三份文件**，再開始工作。
> 全程使用**繁體中文**與使用者溝通（含工具呼叫的 description）。

## 專案一句話
企業級 **AI 文件中心**（不是掃描器）：拍照 → AI 自動修圖／命名／分類／同步。
Flutter 單一程式碼，最終上架 App Store 與 Google Play。

## 平台策略（重要）
- **單一跨平台程式碼**，同時支援 iOS 與 Android。
- **先 Android 實機開發測試**（Windows 環境方便），iOS 之後在 **Mac／雲端（Codemagic）** 編譯與最佳化。
- ⚠️ **不寫 Android 專屬商業邏輯**。平台相依程式（相機／相簿／分享等）一律封裝在 `data/services`
  的實作層、藏在介面（interface）後面；`domain` 與 `presentation` 保持純跨平台。

## 鐵則（使用者明確要求，違反視為錯誤）
1. **商業級標準，禁止 Demo／一次性／難維護程式**。當成會正式上架的產品在做。
2. **全程 Clean Architecture + Modular Architecture**；每個功能是**獨立模組**，彼此不耦合。
3. **所有程式都要有註解**（尤其模組邊界、平台相依處、非顯而易見的邏輯）。
4. **不擅自更換架構或套件**。有更好方案 → 主動提出**優缺點** → 經使用者確認後才動。
5. **從第一天就符合 iOS / Android 最佳實務**，不留「之後再重構」。
6. **權限、效能、資料安全、同步機制**皆以正式商業 App 標準設計。

## 版控與交付紀律
- **一個功能 = 一個 Git commit**（訊息用 Conventional Commits，方便回復版本）。
- **每完成一個功能** → 建立 **Checklist**（`docs/checklists/`），逐項驗證 **Android 與 iPhone 一致**，
  通過才進下一步。
- **每完成一個版本** → 撰寫 **Release Note**（`docs/release-notes/`）。
- **每完成一個重大功能／版本** → 打 **Git Tag**（例：`v1.0.0`）。
- Commit 訊息結尾加：`Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>`

## 與使用者的互動方式
- **需要使用者操作時，一次只給「一個步驟」**，等他完成回報後再給下一步（避免操作失誤）。
- **每完成一步就讓使用者測試**，不要累積多步一次做。
- 遇到錯誤：**直接協助排除，不跳過**。
- 使用者環境：**Windows 11 + PowerShell**；有 **Android 手機與 iPhone**；已裝 Git。

## 開發環境（安裝進度見 `docs/checklists/env-setup.md`）
Flutter SDK · Android Studio + Android SDK · JDK（Android Studio 內建 JBR 可用）· Android 實機（USB 偵錯）。
iOS 工具鏈（Xcode / CocoaPods）需 Mac，暫不在 Windows 進行。

## 目前進度
`V0` 地基建置。下一步：安裝 Flutter → `flutter create` → 套入模組化架構 → 開始 V1。
