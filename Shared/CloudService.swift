import Foundation
import FirebaseAuth
import FirebaseDatabase

/// Shared cloud data layer used by both LOK and LOKAdmin.
/// All writes require a signed-in Firebase user and are still subject to RTDB Rules.
final class CloudService {
    static let shared = CloudService()
    private let root = Database.database().reference()
    private init() {}

    var currentUID: String? { Auth.auth().currentUser?.uid }

    func signIn(email: String, password: String,
                completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error { completion(.failure(error)); return }
            guard let user = result?.user else {
                completion(.failure(NSError(domain: "LOKCloud", code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "登入未取得使用者"])))
                return
            }
            completion(.success(user))
        }
    }

    func signOut() throws { try Auth.auth().signOut() }

    func observeDiscussions(_ receive: @escaping ([CloudDiscussion]) -> Void) -> DatabaseHandle {
        root.child("discussions").observe(.value) { snapshot in
            let rows = snapshot.children.compactMap { child -> CloudDiscussion? in
                guard let item = child as? DataSnapshot,
                      let data = try? JSONSerialization.data(withJSONObject: item.value ?? [:]),
                      let value = try? JSONDecoder().decode(CloudDiscussion.self, from: data) else { return nil }
                return value
            }.sorted { $0.createdAt > $1.createdAt }
            receive(rows)
        }
    }

    func observeMessages(_ receive: @escaping ([CloudMessage]) -> Void) -> DatabaseHandle {
        root.child("messages").observe(.value) { snapshot in
            let rows = snapshot.children.compactMap { child -> CloudMessage? in
                guard let item = child as? DataSnapshot,
                      let data = try? JSONSerialization.data(withJSONObject: item.value ?? [:]),
                      let value = try? JSONDecoder().decode(CloudMessage.self, from: data) else { return nil }
                return value
            }.sorted { $0.createdAt < $1.createdAt }
            receive(rows)
        }
    }

    func removeObserver(at path: String, handle: DatabaseHandle) {
        root.child(path).removeObserver(withHandle: handle)
    }

    func createDiscussion(title: String, body: String,
                          completion: @escaping (Error?) -> Void) {
        guard let uid = currentUID else { completion(authRequired()); return }
        let ref = root.child("discussions").childByAutoId()
        let item = CloudDiscussion(id: ref.key ?? UUID().uuidString,
            authorUID: uid, title: title, body: body,
            createdAt: Date().timeIntervalSince1970, editedAt: nil)
        write(item, to: ref, completion: completion)
    }

    func sendMessage(_ text: String, completion: @escaping (Error?) -> Void) {
        guard let uid = currentUID else { completion(authRequired()); return }
        let ref = root.child("messages").childByAutoId()
        let item = CloudMessage(id: ref.key ?? UUID().uuidString,
            senderUID: uid, text: text,
            createdAt: Date().timeIntervalSince1970, readAt: nil)
        write(item, to: ref, completion: completion)
    }

    /// Updates balance and appends its ledger entry in one RTDB transaction.
    /// The server rules must restrict who may alter balances and validate amounts.
    func addPoints(targetUID: String, amount: Int, reason: String,
                   completion: @escaping (Error?) -> Void) {
        guard let actor = currentUID else { completion(authRequired()); return }
        guard amount != 0, !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            completion(NSError(domain: "LOKCloud", code: -2,
                userInfo: [NSLocalizedDescriptionKey: "點數或原因不可空白"])); return
        }
        let ref = root.child("points")
        ref.runTransactionBlock({ current in
            var data = current.value as? [String: Any] ?? [:]
            var balances = data["balances"] as? [String: Int] ?? [:]
            balances[targetUID, default: 0] += amount
            data["balances"] = balances
            var ledger = data["ledger"] as? [String: Any] ?? [:]
            let entryID = UUID().uuidString
            ledger[entryID] = ["actorUID": actor, "targetUID": targetUID,
                "amount": amount, "reason": reason,
                "createdAt": Date().timeIntervalSince1970] as [String : Any]
            data["ledger"] = ledger
            current.value = data
            return TransactionResult.success(withValue: current)
        }, andCompletionBlock: { error, committed, _ in
            if let error { completion(error) }
            else if committed { completion(nil) }
            else { completion(NSError(domain: "LOKCloud", code: -3,
                userInfo: [NSLocalizedDescriptionKey: "點數交易未提交"])); }
        })
    }

    private func write<T: Encodable>(_ value: T, to ref: DatabaseReference,
                                     completion: @escaping (Error?) -> Void) {
        do {
            let data = try JSONEncoder().encode(value)
            let object = try JSONSerialization.jsonObject(with: data)
            ref.setValue(object, withCompletionBlock: { error, _ in completion(error) })
        } catch { completion(error) }
    }

    private func authRequired() -> Error {
        NSError(domain: "LOKCloud", code: 401,
            userInfo: [NSLocalizedDescriptionKey: "請先使用既有 Firebase 帳號登入"])
    }
}
