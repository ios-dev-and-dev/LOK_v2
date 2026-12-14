
import SwiftUI
import UIKit

struct HomeView: View {
    @StateObject private var cloud = FirebaseService.shared
    @AppStorage("LOK_TermsAccepted") private var termsAccepted = false
    @State private var showTerms = false

    var body: some View {
        NavigationStack {
            List {
                Section("家庭中心") {
                    NavigationLink("公告", destination: AnnouncementsView())
                    NavigationLink("使用條款", destination: TermsView())

                    Button("Beta 更新項目") {
                        cloud.loadBetaInstallURL()
                    }
                }

                Section("續簽服務") {
                    if termsAccepted {
                        Button("查看續簽資訊") {
                            showTerms = true
                        }
                    } else {
                        Button("閱讀七天使用條款") {
                            showTerms = true
                        }
                    }

                    Text(
                        termsAccepted
                        ? "已同意使用條款。續簽連結以管理員發布內容為準。"
                        : "請先閱讀並同意七天使用條款。"
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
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
                    Text(cloud.connectionMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("LOK")
            .task {
                cloud.loadAnnouncements()
                cloud.loadBetaInstallURL()
            }
            .onChange(of: cloud.betaInstallURL) { url in
                if let url {
                    UIApplication.shared.open(url)
                }
            }
            .sheet(isPresented: $showTerms) {
                SevenDayTermsView(
                    termsAccepted: $termsAccepted
                )
            }
            .sheet(isPresented: Binding(
                get: { !termsAccepted },
                set: { _ in }
            )) {
                SevenDayTermsView(
                    termsAccepted: $termsAccepted
                )
            }
        }
    }
}

struct SevenDayTermsView: View {
    @Binding var termsAccepted: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("LOK 七天使用條款")
                        .font(.title.bold())

                    Text("""
                    本 App 使用 Apple 免費簽署方式安裝時，
                    可能受到簽署有效期限限制，通常為 7 天。

                    1. 簽署到期後，App 可能無法正常開啟。
                    2. 使用者可能需要重新簽署及安裝。
                    3. 續簽連結由 LOKAdmin 管理員發布。
                    4. 只有同意本條款的使用者才可取得續簽服務。
                    5. 不同意條款者不提供續簽連結。

                    本條款不代表 App 能自行延長 Apple 的簽署期限。
                    """)

                    Button("同意條款") {
                        termsAccepted = true
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)

                    Button("不同意") {
                        termsAccepted = false
                        dismiss()
                    }
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity)
                }
                .padding()
            }
            .navigationTitle("七天條款")
        }
    }
}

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
                        Date(timeIntervalSince1970: item.timestamp),
                        style: .date
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("公告")
    }
}

struct TermsView: View {
    var body: some View {
        ScrollView {
            Text("""
            LOK 使用說明與條款

            本 App 僅供指定家庭成員使用。
            請勿分享登入資訊，並尊重雙方隱私。
            雲端功能依既有 Firebase 權限設定提供。
            使用前請確認重要資料已同步。

            免費簽署版本可能受到七天簽署期限限制。
            續簽連結由管理員發布。
            """)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("使用條款")
    }
}
