# Checklist — 開發環境安裝（Windows）

目標：Android 端可 `flutter run` 到實機。iOS 工具鏈需 Mac，不在此進行。
狀態：⬜ 未開始 · 🔄 進行中 · ✅ 完成

| # | 步驟 | 狀態 | 備註 |
|---|------|------|------|
| 1 | Flutter SDK 下載（`C:\Users\opopw\dev\flutter`）| ✅ | Flutter 3.44.8 stable |
| 2 | Flutter 加入使用者 PATH | ✅ | 新開的終端機才生效 |
| 3 | `flutter --version` 驗證 | ✅ | Dart 3.12.2 |
| 4 | Android Studio | ✅ | 2026.1.3（已安裝） |
| 5 | Android SDK / platform-tools / cmdline-tools | ✅ | SDK 36；`C:\Users\opopw\AppData\Local\Android\Sdk` |
| 6 | `flutter doctor --android-licenses` 接受授權 | ✅ | All SDK package licenses accepted |
| 7 | Android 手機：開發者選項 + USB 偵錯，接上電腦 | 🔄 | **需使用者操作** |
| 8 | `flutter devices` 看到實機 | ⬜ | |
| 9 | `flutter doctor` Android 部分全綠 | ✅ | `[√] Android toolchain (SDK 36.0.0)` |

> Visual Studio (C++) 的 [X] 可忽略（Windows 桌面 App 才需要，本專案為 Android/iOS 手機）。
> 只剩「接上手機」一步，即可在實機執行、測試掃描/OCR。
