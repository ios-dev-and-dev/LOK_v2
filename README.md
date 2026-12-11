# LOK V2 正式版

此資料夾是可自行產生 Xcode 專案的 SwiftUI 原始碼包，最低部署版本 iOS 16.0。它不是已簽署 IPA，也不包含憑證、Provisioning Profile 或 Firebase 私密 plist。

## 專案
- `LOK/`：家庭成員 App，Bundle ID `app.pig365.LOK`
- `LOKAdmin/`：管理員 App，Bundle ID `app.pig365.LOKadmin`
- `Shared/`：共用 Firebase 與資料模型
- `project.yml`：XcodeGen 專案描述

## Firebase
兩個 App 沿用既有 Firebase 專案 `app-pig365-lokapp` 與既有 Realtime Database，不建立新專案、不要求更換資料庫。請將原本對應 App 的 `GoogleService-Info.plist` 分別放在 `LOK/GoogleService-Info.plist` 與 `LOKAdmin/GoogleService-Info.plist`。本 ZIP 不含該私密設定檔。

兩個版本都連到同一 Firebase 專案與同一 Realtime Database。`Shared/CloudService.swift` 已加入 Firebase Authentication 登入、討論即時監聽/新增、訊息即時監聽/傳送，以及以 RTDB transaction 更新點數餘額與流水。這些是實際 Firebase SDK 呼叫，不是本機假資料。Beta 的 21 項其餘系統功能仍有部分屬於功能規劃/入口，不能視為全部完成。

**啟用前必要條件：** 將原本兩個 App 各自的 `GoogleService-Info.plist` 放入指定位置；在既有 Firebase Authentication 中使用已建立的雙人帳號；並先核對既有 Realtime Database Rules。此包不會自行開放公開讀寫，也不會替你覆寫現有 Rules。點數交易雖在 RTDB 同一節點以 transaction 更新餘額及流水，仍必須由 Rules 限制管理員與可操作的對象。

## 產生 Xcode 專案
在有 Xcode 與 XcodeGen 的 macOS 環境執行：
```sh
xcodegen generate
open LOK_V2.xcodeproj
```

## CodeMagic
可沿用既有 CodeMagic workflow；需在 workflow 指定正確 scheme（`LOK` 或 `LOKAdmin`）及簽署設定。ZIP 不含 Apple 憑證與描述檔。

## 功能範圍
- 啟動流程與 SwiftUI 主介面整理。
- 公告列表讀取既有 Firebase Realtime Database `announcements`。
- 條款/使用說明頁。
- 管理員公告管理入口。
- 正式版「Beta 更新項目」入口，從既有 `settings/betaInstallURL` 讀取安裝網址並嘗試開啟；尚未設定網址時顯示明確提示。
- 正式版只保留穩定功能，不放入 Beta 實驗功能。

## 重要限制
- 本包是重建的原始碼基礎，不代表已在 Xcode / CodeMagic 完整編譯、簽署或實機驗證。
- ActivityKit、WidgetKit、App Intents、SharePlay、Core Haptics、Metal、Spotlight 等功能需要各自的 Extension、Entitlements、裝置能力或額外整合；此版本提供功能入口與設計骨架，不宣稱所有系統整合已完成。
- CloudService 提供實際雲端資料層 API；現有畫面尚未全部接上完整登入、錯誤處理與管理流程，不能宣稱整套產品已完成。
- 本 ZIP 未包含帳號密碼、Firebase plist、憑證或 Provisioning Profile。
