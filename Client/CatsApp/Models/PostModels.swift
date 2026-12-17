import Foundation

struct Post: Codable, Identifiable {
    let id: String
    let postID: String
    let title: String?
    let catpunsTitle:String?
    let description: String?
    let catpuns: String?
    let imageURL: [String]
    let date: String?
    let favorite: [String]
    let hidden: Bool?
    let cattype: Int?
    let ai: Bool?

    var dateValue: Date? {
        guard let date = date else { return nil }
        return Post.dateFormatter.date(from: date)
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return f
    }()
}

struct UPPost: Codable {
    let id: String
    let postID: String
    let title: String
    let catpunsTitle: String
    let description: String
    let catpuns:String
    let imageURL: [String]
    let date: String
    let favorite: [String]
    let hidden: Bool
    let cattype: Int
    let ai: Bool?
    let delkey:String
}

// MARK: - アップロードレスポンス構造体
struct UploadResponse: Codable {
    let success: Bool
    let message: String?
    let error: String?
}

// MARK: - 投稿アップロード処理

struct WordCheckResponse: Codable {
    let judge:Bool
    let reason:String?
}

struct PostQuery: Equatable {
    let server: String
    var author: String?
    var postID: String?
    var columns: String?
    var text: String?
    var offline = false
}
