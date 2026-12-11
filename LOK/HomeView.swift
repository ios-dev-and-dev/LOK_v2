import SwiftUI
import UIKit

struct HomeView: View {
    @StateObject private var cloud = FirebaseService.shared
    var body: some View {
        NavigationStack {
            List {
                Section("家庭中心") {
                    NavigationLink("公告", destination: AnnouncementsView())
                    NavigationLink("使用條款", destination: TermsView())
                    Button("Beta 更新項目") { cloud.loadBetaInstallURL() }
                }

                Section { Text(cloud.connectionMessage).font(.footnote).foregroundStyle(.secondary) }
            }
            .navigationTitle("LOK")
            .task { cloud.loadAnnouncements(); cloud.loadBetaInstallURL() }
            .onChange(of: cloud.betaInstallURL) { url in if let url { UIApplication.shared.open(url) } }
        }
    }
}

struct AnnouncementsView: View {
    @StateObject private var cloud = FirebaseService.shared
    var body: some View { List(cloud.announcements) { item in VStack(alignment: .leading, spacing: 6) { Text(item.title).font(.headline); Text(item.body); if item.timestamp > 0 { Text(Date(timeIntervalSince1970: item.timestamp), style: .date).font(.caption).foregroundStyle(.secondary) } } }.navigationTitle("公告") }
}
struct TermsView: View {
    var body: some View { ScrollView { Text("LOK 使用說明與條款\n\n本 App 僅供指定家庭成員使用。請勿分享登入資訊，並尊重雙方隱私。雲端功能依既有 Firebase 權限設定提供。使用前請確認重要資料已同步。") .frame(maxWidth: .infinity, alignment: .leading).padding() }.navigationTitle("使用條款") }
}
