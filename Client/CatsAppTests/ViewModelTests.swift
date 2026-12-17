import Foundation
import Testing
#if canImport(CatsApp_DevKit)
@testable import CatsApp_DevKit
#else
@testable import CatsApp
#endif

@MainActor
private final class StubPosts: PostLoading {
    var queries: [PostQuery] = []
    var result: [Post]? = []
    var pending: CheckedContinuation<[Post]?, Never>?

    func fetch(_ query: PostQuery) async -> [Post]? {
        queries.append(query)
        if query.text == "pending" {
            return await withCheckedContinuation { pending = $0 }
        }
        return result
    }
}

@MainActor
struct ViewModelTests {
    private let server = "https://test.invalid/API"

    @Test func offlineSkipsNetwork() async {
        let service = StubPosts()
        let model = TimelineViewModel(service: service)
        await model.load(PostQuery(server: server, offline: true))
        #expect(service.queries.isEmpty)
        #expect(!model.isLoading)
    }

    @Test func detailAndFailedRefresh() async {
        let service = StubPosts()
        let model = TimelineViewModel(service: service)
        let query = PostQuery(server: server, postID: "42")
        await model.load(query)
        #expect(model.showNotFound)
        service.result = NullPost
        await model.load(query)
        #expect(!model.showNotFound)
        service.result = nil
        await model.load(query)
        #expect(model.posts.first?.postID == NullPost.first?.postID)
        #expect(service.queries == [query, query, query])
        #expect(!model.isLoading)
    }

    @Test func staleSearchDoesNotReplaceLatestResults() async {
        let service = StubPosts()
        let model = TimelineViewModel(service: service)
        let first = Task { await model.load(PostQuery(server: server, text: "pending")) }
        while service.pending == nil { await Task.yield() }
        await model.load(PostQuery(server: server, text: "next"))
        service.pending?.resume(returning: NullPost)
        await first.value
        #expect(model.posts.isEmpty)
        #expect(!model.isLoading)
    }

    @Test func missingTitleStopsBeforeUpload() async {
        let model = UploadViewModel()
        await model.submit(accountID: "test", identifier: "test", server: server)
        #expect(model.showAlert)
        #expect(!model.isUploaded)
        #expect(!model.loading)
    }

    @Test func profilePreservesPrivateAccountData() {
        let account = User(id: "cat", ssohash: "test", deviceToken: ["device"], displayname: "old",
                           icon: nil, verification: false, hidden: false, profile: nil)
        let profile = Profile(id: "cat", displayname: "new", icon: nil, verification: false, hidden: false, profile: nil)
        let updated = profile.asUser(preserving: account)
        #expect(updated.ssohash == account.ssohash)
        #expect(updated.deviceToken == account.deviceToken)
        #expect(updated.displayname == "new")
        #expect(profile.asUser().ssohash.isEmpty)
    }

    @Test func missingIdentityStopsBeforeProfileSave() async {
        let model = ProfileEditViewModel()
        let saved = await model.save(session: SessionViewModel(), token: "", newUser: false)
        #expect(saved == nil)
        #expect(model.showAlert)
        #expect(!model.loading)
    }
}
