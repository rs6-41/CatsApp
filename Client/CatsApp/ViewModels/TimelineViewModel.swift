import Foundation
import Observation

@MainActor @Observable
final class TimelineViewModel {
    private(set) var posts: [Post] = []
    private(set) var isLoading = false
    private(set) var showNotFound = false
    private let service: any PostLoading
    private var requestID = UUID()

    convenience init() { self.init(service: PostService()) }

    init(service: any PostLoading) {
        self.service = service
    }

    func load(_ query: PostQuery) async {
        let id = UUID()
        requestID = id
        isLoading = !query.offline
        defer { if requestID == id { isLoading = false } }
        guard !query.offline, let result = await service.fetch(query),
              !Task.isCancelled, requestID == id else { return }
        posts = result
        showNotFound = result.isEmpty
    }
}
