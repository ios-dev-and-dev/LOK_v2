
import SwiftUI

struct AdminHomeView: View {
    @State private var renewalURL = ""
    @State private var publishedURL = ""
    @State private var statusMessage = ""

    var body: some View {
        NavigationStack {
            List {
                Section("管理中心") {
                    NavigationLink(
                        "公告管理",
                        destination: AdminAnnouncementsView()
                    )

                    NavigationLink(
                        "系統設定",
                        destination: AdminSettingsView()
                    )
                }

                Section("續簽連結管理") {
                    TextField(
                        "輸入續簽安裝網址",
                        text: $renewalURL
                    )
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)

                    Button("發布續簽連結") {
                        guard
                            let url = URL(string: renewalURL),
                            url.scheme == "https",
                            url.host != nil
                        else {
                            statusMessage = "請輸入有效的 HTTPS 網址。"
                            return
                        }

                        publishedURL = renewalURL
                        statusMessage = "網址已暫存在本畫面，尚未發布至 Firebase。"
                    }

                    if !publishedURL.isEmpty {
                        Text("目前輸入的網址：")
                            .font(.caption)

                        Text(publishedURL)
                            .font(.footnote)
                            .textSelection(.enabled)

                        Button("撤下連結", role: .destructive) {
                            publishedURL = ""
                            renewalURL = ""
                            statusMessage = "本畫面已清除網址，尚未同步 Firebase。"
                        }
                    }

                    if !statusMessage.isEmpty {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("版本資訊") {
                    HStack {
                        Text("目前版本")
                        Spacer()
                        Text("v2.0.1#bug")
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Text(
                        "管理員操作需由既有 Firebase 身份與 RTDB Rules 驗證。此包不建立公開寫入權限。"
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("LOKAdmin")
        }
    }
}

struct AdminAnnouncementsView: View {
    var body: some View {
        PlaceholderScreen(
            title: "公告管理",
            symbol: "megaphone",
            detail: "管理介面骨架已建立。寫入功能須接上既有管理員身份與安全規則。"
        )
        .navigationTitle("公告管理")
    }
}

struct AdminSettingsView: View {
    var body: some View {
        List {
            LabeledContent(
                "Beta 安裝網址",
                value: "settings/betaInstallURL"
            )

            Text(
                "請在既有 Firebase 設定節點維護 HTTPS OTA 安裝網址。"
            )
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("系統設定")
    }
}

struct AdminPlaceholder: View {
    let title: String

    var body: some View {
        PlaceholderScreen(
            title: title,
            symbol: "slider.horizontal.3",
            detail: "管理功能入口已建立，等待權限與雲端交易整合。"
        )
        .navigationTitle(title)
    }
}

struct PlaceholderScreen: View {
    let title: String
    let symbol: String
    let detail: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text(title)
                .font(.title2.bold())

            Text(detail)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
