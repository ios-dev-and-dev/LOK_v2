import Foundation

struct CloudDiscussion: Identifiable, Codable {
    var id: String
    var authorUID: String
    var title: String
    var body: String
    var createdAt: TimeInterval
    var editedAt: TimeInterval?
}

struct CloudMessage: Identifiable, Codable {
    var id: String
    var senderUID: String
    var text: String
    var createdAt: TimeInterval
    var readAt: TimeInterval?
}

struct CloudPointEntry: Identifiable, Codable {
    var id: String
    var actorUID: String
    var targetUID: String
    var amount: Int
    var reason: String
    var createdAt: TimeInterval
}
