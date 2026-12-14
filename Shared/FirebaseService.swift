
import Foundation
import Combine
import FirebaseCore
import FirebaseDatabase

@MainActor
final class FirebaseService: ObservableObject {

    static let shared = FirebaseService()

    // MARK: - Firebase Database

    private lazy var db: DatabaseReference = {
        Database.database().reference()
    }()

    private var renewalRef: DatabaseReference {
        db.child("settings").child("renewal")
    }

    // MARK: - Published Data

    @Published var announcements: [Announcement] = []

    @Published var betaInstallURL: URL?

    @Published var connectionMessage = "尚未讀取雲端資料"

    @Published var renewalURL: URL?

    @Published var renewalEnabled = false

    @Published var renewalMessage = "尚未讀取續簽資訊"

    @Published var isPublishingRenewal = false

    // MARK: - Initialization

    private init() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }

    // MARK: - Announcements

    func loadAnnouncements() {
        db.child("announcements")
            .observeSingleEvent(of: .value) { [weak self] snapshot in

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
                }
                .sorted {
                    $0.timestamp > $1.timestamp
                }

                Task { @MainActor in
                    self?.announcements = items
                    self?.connectionMessage = "公告已更新"
                }
            }
    }

    // MARK: - Beta Installation URL

    func loadBetaInstallURL() {
        db.child("settings/betaInstallURL")
            .observeSingleEvent(of: .value) { [weak self] snapshot in

                let raw = snapshot.value as? String

                Task { @MainActor in
                    if let raw,
                       let url = URL(string: raw),
                       url.scheme == "https" {
                        self?.betaInstallURL = url
                    } else {
                        self?.betaInstallURL = nil
                    }
                }
            }
    }

    // MARK: - Renewal URL: Frontend

    func loadRenewalURL() {
        renewalRef.observeSingleEvent(of: .value) {
            [weak self] snapshot in

            let values = snapshot.value as? [String: Any] ?? [:]

            let enabled = values["enabled"] as? Bool ?? false
            let raw = values["url"] as? String

            Task { @MainActor in
                guard let self else { return }

                self.renewalEnabled = enabled

                if enabled,
                   let raw,
                   let url = URL(string: raw),
                   url.scheme == "https",
                   url.host != nil {

                    self.renewalURL = url
                    self.renewalMessage = "管理員已發布續簽連結"

                } else {
                    self.renewalURL = nil
                    self.renewalMessage = "目前沒有可用的續簽連結"
                }
            }
        }
    }

    // MARK: - Renewal URL: Admin Publish

    func publishRenewalURL(
        _ rawURL: String,
        completion: ((Bool, String) -> Void)? = nil
    ) {
        let trimmedURL = rawURL.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard
            let url = URL(string: trimmedURL),
            url.scheme == "https",
            url.host != nil
        else {
            completion?(false, "請輸入有效的 HTTPS 續簽網址")
            return
        }

        isPublishingRenewal = true

        let data: [String: Any] = [
            "enabled": true,
            "url": trimmedURL,
            "updatedAt": ServerValue.timestamp()
        ]

        renewalRef.setValue(data) { [weak self] error, _ in

            Task { @MainActor in
                guard let self else { return }

                self.isPublishingRenewal = false

                if let error {
                    self.renewalMessage = "發布失敗：\(error.localizedDescription)"
                    completion?(false, self.renewalMessage)
                    return
                }

                self.renewalEnabled = true
                self.renewalURL = url
                self.renewalMessage = "管理員已發布續簽連結"

                completion?(true, "續簽連結發布成功")
            }
        }
    }

    // MARK: - Renewal URL: Admin Withdraw

    func withdrawRenewalURL(
        completion: ((Bool, String) -> Void)? = nil
    ) {
        let data: [String: Any] = [
            "enabled": false,
            "url": NSNull(),
            "updatedAt": ServerValue.timestamp()
        ]

        renewalRef.setValue(data) { [weak self] error, _ in

            Task { @MainActor in
                guard let self else { return }

                if let error {
                    completion?(
                        false,
                        "撤下失敗：\(error.localizedDescription)"
                    )
                    return
                }

                self.renewalEnabled = false
                self.renewalURL = nil
                self.renewalMessage = "續簽連結已撤下"

                completion?(true, "續簽連結已撤下")
            }
        }
    }
}

// MARK: - Announcement Model

struct Announcement: Identifiable {
    let id: String
    let title: String
    let body: String
    let timestamp: Double
}
