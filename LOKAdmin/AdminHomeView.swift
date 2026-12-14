
import SwiftUI

struct AdminHomeView: View {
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

                    NavigationLink(
                        "續簽連結管理",
                        destination: AdminRenewalView()
                    )
                }

                Section {
                    Text(
                        "管理員操作仍須由 Firebase 身份與 RTDB Rules 驗證。"
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("LOKAdmin")
        }
    }
}

// MARK: - Announcement Management

struct AdminAnnouncementsView: View {
    var body: some View {
        PlaceholderScreen(
            title: "公告管理",
            symbol: "megaphone",
            detail: "管理介面骨架已建立。公告寫入功能仍須接上管理員身份與安全規則。"
        )
        .navigationTitle("公告管理")
    }
}

// MARK: - System Settings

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

// MARK: - Renewal URL Management

struct AdminRenewalView: View {
    @StateObject private var cloud = FirebaseService.shared

    @State private var renewalURLText = ""

    @State private var showAlert = false

    @State private var alertMessage = ""

    var body: some View {
        Form {
            Section("發布續簽網址") {
                TextField(
                    "輸入 HTTPS 續簽網址",
                    text: $renewalURLText
                )
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                Button {
                    publishURL()
                } label: {
                    if cloud.isPublishingRenewal {
                        ProgressView()
                    } else {
                        Label(
                            "發布／更新續簽網址",
                            systemImage: "arrow.up.circle"
                        )
                    }
                }
                .disabled(
                    cloud.isPublishingRenewal ||
                    renewalURLText.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )
            }

            Section("目前發布狀態") {
                HStack {
                    Text("狀態")

                    Spacer()

                    Text(
                        cloud.renewalEnabled
                        ? "已發布"
                        : "未發布"
                    )
                    .foregroundStyle(
                        cloud.renewalEnabled ? .green : .secondary
                    )
                }

                if let url = cloud.renewalURL {
                    LabeledContent(
                        "目前網址",
                        value: url.absoluteString
                    )
                    .textSelection(.enabled)
                } else {
                    Text("目前沒有有效的續簽網址")
                        .foregroundStyle(.secondary)
                }

                Text(cloud.renewalMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Button(
                    "重新讀取雲端狀態",
                    systemImage: "arrow.clockwise"
                ) {
                    cloud.loadRenewalURL()
                }
            }

            Section("撤下續簽網址") {
                Button(
                    role: .destructive
                ) {
                    withdrawURL()
                } label: {
                    Label(
                        "撤下目前續簽網址",
                        systemImage: "xmark.circle"
                    )
                }
                .disabled(cloud.isPublishingRenewal)

                Text(
                    "撤下後，前台將不再顯示續簽網址。"
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("續簽連結管理")
        .task {
            cloud.loadRenewalURL()
        }
        .alert(
            "續簽連結管理",
            isPresented: $showAlert
        ) {
            Button("好", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    private func publishURL() {
        cloud.publishRenewalURL(renewalURLText) {
            success, message in

            alertMessage = message
            showAlert = true

            if success {
                renewalURLText = ""
            }
        }
    }

    private func withdrawURL() {
        cloud.withdrawRenewalURL {
            success, message in

            alertMessage = message
            showAlert = true
        }
    }
}

// MARK: - Placeholder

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
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }
}
