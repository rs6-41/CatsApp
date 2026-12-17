import Foundation

struct NotificationData: Codable, Identifiable {
    let id: String
    let type:String
    let sender:String
    let postid:String
    let readed:Bool
}
