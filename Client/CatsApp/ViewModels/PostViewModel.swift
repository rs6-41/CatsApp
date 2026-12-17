import Observation

@MainActor @Observable
final class PostViewModel {
    private(set) var favorites = Set<String>()
    private(set) var isUpdating = false
    private let service: PostService

    convenience init() { self.init(service: PostService()) }

    init(service: PostService) { self.service = service }

    func updateWidget(post: Post?, author: User) async {
        await WidgetService().update(post: post, userInfo: author)
    }

    func configure(_ post: Post?) {
        favorites = Set(post?.favorite ?? [])
    }

    func toggle(_ post: Post?, actor: String, server: String) async {
        guard let post, !actor.isEmpty, !isUpdating else { return }
        isUpdating = true
        defer { isUpdating = false }
        let cancel = favorites.contains(actor)
        guard await service.favPost(postID: post.postID, userID: actor, cancel: cancel,
                                    toUserID: post.id, server) else { return }
        if cancel { favorites.remove(actor) } else { favorites.insert(actor) }
    }

    func delete(key: String, server: String) async -> String? {
        await service.deletePost(key: key, server)
    }
}
