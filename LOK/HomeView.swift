
import SwiftUI
import UIKit

struct HomeView: View {
    @StateObject private var cloud = FirebaseService.shared

    @AppStorage("LOK_TermsAccepted")
    private var termsAccepted = false

    var body: some View {
        NavigationStack {
            List {
                Section("家庭中心") {
                    NavigationLink(
                        "公告",
                        destination: AnnouncementsView()
                    )

                    NavigationLink(
                        "七天使用條款",
                        destination: TermsView()
                    )

                    Button("Beta 更新項目") {
                        cloud.loadBetaInstallURL()
                    }
                }

                Section("續簽服務") {
                    if !termsAccepted {
                        NavigationLink(
                            "閱讀並同意七天使用條款",
                            destination: TermsView()
                        )

                        Text("同意條款後，才能查看管理員發布的續簽連結。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                    } else {
                        Button("重新讀取續簽資訊") {
                            cloud.loadRenewalURL()
                        }

                        if cloud.renewalEnabled,
                           let url = cloud.renewalURL {

                            Link(
                                destination: url
                            ) {
                                Label(
                                    "前往續簽安裝",
                                    systemImage: "arrow.down.circle"
                                )
                            }

                        } else {
                            Text(cloud.renewalMessage)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    Text(cloud.connectionMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("LOK")
            .task {
                cloud.loadAnnouncements()
                cloud.loadBetaInstallURL()

                if termsAccepted {
                    cloud.loadRenewalURL()
                }
            }
            .onChange(of: termsAccepted) { _, accepted in
                if accepted {
                    cloud.loadRenewalURL()
                } else {
                    cloud.renewalURL = nil
                    cloud.renewalEnabled = false
                }
            }
            .onChange(of: cloud.betaInstallURL) { _, url in
                if let url {
                    UIApplication.shared.open(url)
                }
            }
        }
    }
}

// MARK: - Announcements

struct AnnouncementsView: View {
    @StateObject private var cloud = FirebaseService.shared

    var body: some View {
        List(cloud.announcements) { item in
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.headline)

                Text(item.body)

                if item.timestamp > 0 {
                    Text(
                        Date(
                            timeIntervalSince1970: item.timestamp
                        ),
                        style: .date
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
        .navigationTitle("公告")
        .task {
            cloud.loadAnnouncements()
        }
    }
}

// MARK: - Seven-Day Terms

struct TermsView: View {
    @AppStorage("LOK_TermsAccepted")
    private var termsAccepted = false

    @Environment(\.dismiss)
    private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("LOK 七天使用條款")
                    .font(.title.bold())

                Text("""
                使用 LOK 前，請先閱讀以下條款。

                1. LOK 的免費簽署版本可能受到 Apple 免費開發簽署期限限制。

                2. 免費簽署的 App 通常需要在簽署期限到期後重新簽署及安裝。

                3. 續簽安裝網址由 LOKAdmin 管理員發布、更新或撤下。

                4. 同意本條款後，LOK 才會在畫面中顯示目前可用的續簽網址。

                5. 不同意本條款，將不會在 LOK 畫面提供續簽網址。

                6. 續簽網址可能因管理員撤下或更新而失效。

                7. 本條款同意紀錄目前儲存在本機裝置。
                """)
                .fixedSize(horizontal: false, vertical: true)

                if termsAccepted {
                    Label(
                        "你已同意七天使用條款",
                        systemImage: "checkmark.circle.fill"
                    )
                    .foregroundStyle(.green)

                    Button("取消同意") {
                        termsAccepted = false
                        dismiss()
                    }
                    .foregroundStyle(.red)

                } else {
                    Button {
                        termsAccepted = true
                        dismiss()
                    } label: {
                        Text("我已閱讀並同意")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                }

                Text("不同意條款即可返回，不會提供續簽網址。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("使用條款")
        .navigationBarTitleDisplayMode(.inline)
    }
}
