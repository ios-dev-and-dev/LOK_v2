
import Foundation
import Combine
import FirebaseCore
import FirebaseDatabase

@MainActor
final class FirebaseService: ObservableObject {
    static let shared = FirebaseService()

    // 延遲建立，確保 Firebase 已完成初始化
    private lazy var db: DatabaseReference = {
        Database.database().reference()
    }()

    @Published var announcements: [Announcement] = []
    @Published var betaInstallURL: URL?
    @Published var connectionMessage = "尚未讀取雲端資料"

    private init() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }

    func loadAnnouncements() {
        db.child("announcements").observeSingleEvent(of: .value) {
            [weak self] snapshot in

            let values = snapshot.children.allObjects.compactMap {
                $0 as? DataSnapshot
            }

            let items = values.compactMap { snap -> Announcement? in
                let v = snap.value as? [String: Any] ?? [:]

                return Announcement(
                    id: snap.key,
                    title: v["title"] as? String ?? "公告",
                    body: v["body"] as? String ?? "",
                    timestamp: v["timestamp"] as? Double ?? 0
                )
            }.sorted {
                $0.timestamp > $1.timestamp
            }

            Task { @MainActor in
                self?.announcements = items
                self?.connectionMessage = "公告已更新"
            }
        }
    }

    func loadBetaInstallURL() {
        db.child("settings/betaInstallURL")
            .observeSingleEvent(of: .value) { [weak self] snapshot in

                let raw = snapshot.value as? String

                Task { @MainActor in
                    if let raw,
                       let url = URL(string: raw),
                       url.scheme == "https" {
                        self?.betaInstallURL = url
                    }
                }
            }
    }
}

struct Announcement: Identifiable {
    let id: String
    let title: String
    let body: String
    let timestamp: Double
}
