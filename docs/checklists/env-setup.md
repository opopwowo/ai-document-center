# Checklist — 開發環境安裝（Windows）

目標：Android 端可 `flutter run` 到實機。iOS 工具鏈需 Mac，不在此進行。
狀態：⬜ 未開始 · 🔄 進行中 · ✅ 完成

| # | 步驟 | 狀態 | 備註 |
|---|------|------|------|
| 1 | Flutter SDK 下載（git clone stable → `C:\Users\opopw\dev\flutter`）| 🔄 | 背景下載中 |
| 2 | Flutter 加入使用者 PATH | ⬜ | 由 Claude 設定 |
| 3 | `flutter --version` 驗證（首次會自動下載 Dart SDK）| ⬜ | |
| 4 | Android Studio 安裝（`winget install Google.AndroidStudio`）| ⬜ | 內建 JDK/JBR |
| 5 | Android SDK / platform-tools / cmdline-tools | ⬜ | Android Studio SDK Manager |
| 6 | `flutter doctor --android-licenses` 接受授權 | ⬜ | |
| 7 | Android 手機：開發者選項 + USB 偵錯，接上電腦 | ⬜ | **需使用者操作** |
| 8 | `flutter devices` 看到實機 | ⬜ | |
| 9 | `flutter doctor` Android 部分全綠 | ⬜ | |

> 每完成一步就更新此表並讓使用者測試；一次只給使用者一個需親自操作的步驟（#7）。
