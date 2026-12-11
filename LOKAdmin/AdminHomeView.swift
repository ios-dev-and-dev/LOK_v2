import SwiftUI

struct AdminHomeView: View {
    var body: some View { NavigationStack { List {
        Section("管理中心") { NavigationLink("公告管理", destination: AdminAnnouncementsView()); NavigationLink("系統設定", destination: AdminSettingsView()) }

        Section { Text("管理員操作需由既有 Firebase 身份與 RTDB Rules 驗證。此包不建立公開寫入權限。") .font(.footnote).foregroundStyle(.secondary) }
    }.navigationTitle("LOKAdmin") } }
}
struct AdminAnnouncementsView: View { var body: some View { PlaceholderScreen(title: "公告管理", symbol: "megaphone", detail: "管理介面骨架已建立。寫入功能須接上既有管理員身份與安全規則。") .navigationTitle("公告管理") } }
struct AdminSettingsView: View { var body: some View { List { LabeledContent("Beta 安裝網址", value: "settings/betaInstallURL") ; Text("請在既有 Firebase 設定節點維護 HTTPS OTA 安裝網址。") .font(.footnote).foregroundStyle(.secondary) }.navigationTitle("系統設定") } }
struct AdminPlaceholder: View { let title: String; var body: some View { PlaceholderScreen(title: title, symbol: "slider.horizontal.3", detail: "管理功能入口已建立，等待權限與雲端交易整合。") .navigationTitle(title) } }

struct PlaceholderScreen: View { let title: String; let symbol: String; let detail: String; var body: some View { VStack(spacing: 12) { Image(systemName: symbol).font(.largeTitle).foregroundStyle(.secondary); Text(title).font(.title2.bold()); Text(detail).multilineTextAlignment(.center).foregroundStyle(.secondary) }.padding().frame(maxWidth: .infinity, maxHeight: .infinity) } }
