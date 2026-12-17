import Foundation

struct User: Codable {
    let id: String
    let ssohash: String
    let deviceToken: [String?]?
    let displayname: String
    let icon: String?
    let verification: Bool?
    let hidden: Bool?
    let profile: String?
}

struct DeviceTokenResponse: Codable {
    let message:String
}

struct CheckResponse<T: Codable>: Codable {
    let status: Bool
    let message: T?
}
struct CheckMessage: Codable {
    let uuid: String?
    let ja: String?
    let en: String?
    let cs: String?
    let ct: String?
}
