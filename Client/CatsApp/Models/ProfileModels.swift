import Foundation

struct Profile: Codable {
    let id: String
    let displayname: String
    let icon: String?
    let verification: Bool?
    let hidden: Bool?
    let profile: String?
}

enum ProfileSaveResult { case saved, conflict, failed }

extension Profile {
    func asUser(preserving account: User? = nil) -> User {
        User(id: id, ssohash: account?.ssohash ?? "", deviceToken: account?.deviceToken ?? [],
             displayname: displayname, icon: icon, verification: verification, hidden: hidden, profile: profile)
    }
}
