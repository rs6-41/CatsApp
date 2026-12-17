import SwiftUI
import PhotosUI

@MainActor @Observable
final class ProfileEditViewModel {
    var name = ""
    var profile = ""
    var iconURL = "https://cat.rs6apps.com/images/defaultIcon.jpg"
    var id = ""
    private(set) var loading = false
    var showAlert = false
    private(set) var alertMessage: LocalizedStringKey = ""
    private let profiles: ProfileService
    private let images: ImageService

    convenience init() { self.init(profiles: ProfileService(), images: ImageService()) }

    init(profiles: ProfileService, images: ImageService) {
        self.profiles = profiles
        self.images = images
    }

    func populate(_ user: User) {
        guard id.isEmpty else { return }
        id = user.id
        name = user.displayname
        profile = user.profile ?? ""
        iconURL = user.icon ?? ""
    }

    private func fail(_ message: LocalizedStringKey) {
        alertMessage = message
        showAlert = true
    }

    func select(_ item: PhotosPickerItem?, server: String) async {
        guard let item, !loading else { return }
        loading = true
        defer { loading = false }
        guard let data = try? await item.loadTransferable(type: Data.self),
              let jpeg = UIImage(data: data)?.jpegData(compressionQuality: 1) else {
            if !Task.isCancelled { fail("upload.form.convertError") }
            return
        }
        let (ok, url) = await images.uploadImage(imageData: jpeg, fileName: "icon_\(UUID()).jpg", server: server)
        guard !Task.isCancelled else { return }
        if ok { iconURL = url } else { fail("upload.error.uperror") }
    }

    func save(session: SessionViewModel, token: String, newUser: Bool) async -> User? {
        guard !loading else { return nil }
        guard let hash = session.userIdentifier, !hash.isEmpty else {
            fail("error.reloginRequired")
            return nil
        }
        loading = true
        defer { loading = false }
        let server = session.server
        let current = session.userInfo
        let accountID = newUser ? id : current.id
        let result = await profiles.editProfile(ssohash: hash, id: accountID, deviceToken: token,
            displayname: name.isEmpty ? current.displayname : name,
            icon: iconURL.isEmpty ? current.icon ?? "" : iconURL,
            profile: profile.isEmpty ? current.profile ?? "" : profile, server)
        guard result == .saved else {
            fail(result == .conflict ? "profile.edit.error.userID" : "profile.edit.error.save")
            return nil
        }
        guard let updated = await profiles.getProfile(accountID, server: server),
              session.userIdentifier == hash, session.server == server else {
            fail("profile.edit.error.save")
            return nil
        }
        return User(id: updated.id, ssohash: hash, deviceToken: current.deviceToken,
                    displayname: updated.displayname, icon: updated.icon, verification: updated.verification,
                    hidden: updated.hidden, profile: updated.profile)
    }
}
