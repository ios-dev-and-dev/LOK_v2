import Foundation

struct DiscussionPost: Identifiable, Codable {
    var id: String
    var authorID: String
    var title: String
    var body: String
    var parentID: String?
    var createdAt: Double
    var editedAt: Double?
}
struct ChatMessage: Identifiable, Codable {
    var id: String
    var senderID: String
    var text: String
    var createdAt: Double
    var editedAt: Double?
    var readAt: Double?
}
struct PointTransaction: Identifiable, Codable {
    var id: String
    var actorID: String
    var targetID: String
    var amount: Int
    var reason: String
    var createdAt: Double
    var reversedBy: String?
}
