import Combine

@MainActor
final class SessionViewModel: ObservableObject {
    @Published var userIdentifier: String?
    @Published var userIdentifier512: String?
    @Published var server: String = ""
    @Published var userInfo: User = NullUser
    @Published var posts: [Post] = []

    private let account: AccountService

    convenience init() { self.init(account: AccountService()) }

    init(account: AccountService) {
        self.account = account
    }

    func loadAccount(signinStatus: Bool, offlineDebugMode: Bool) async -> (User?, Bool) {
        guard signinStatus, !offlineDebugMode else { return (nil, false) }
        let info = await account.accountInfo(userIdentifier ?? "", server: server)
        return (info, info == nil)
    }

    func registerToken(_ token: String) async -> Bool {
        await account.deviceTokenUpdate(deviceToken: token, ssohash: userInfo.ssohash, server)
    }

    func serverStatus(_ url: String) async -> (Bool, Bool, CheckMessage?) {
        await account.checkServer(url)
    }

    private let auth = AuthService()

    func signOut() throws { try auth.signOut() }

    func deleteIdentity() async throws {
        try await auth.deleteCurrentUser()
        userIdentifier = nil
        userInfo = NullUser
    }

    func removeAccount(hash: String) async -> Bool {
        await account.delUser(ssohash: hash, server) ?? false
    }
}
