import Foundation
import Observation

@MainActor @Observable
final class ProfileViewModel {
    private(set) var info: User?
    private let service: ProfileService

    convenience init() { self.init(service: ProfileService()) }

    init(service: ProfileService) { self.service = service }

    func load(id: String, server: String, offline: Bool = false, preserving account: User? = nil) async {
        if offline {
            info = SessionViewModel.previewData.userInfo
            return
        }
        let profile = await service.getProfile(id, server: server)
        guard !Task.isCancelled else { return }
        info = profile?.asUser(preserving: account) ?? account ?? NullUser
    }
}
