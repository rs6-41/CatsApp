import Observation

@MainActor @Observable
final class NotificationViewModel {
    private(set) var items: [NotificationData] = []
    private(set) var isLoading = false
    private let service: NotificationService

    convenience init() { self.init(service: NotificationService()) }

    init(service: NotificationService) { self.service = service }

    func load(id: String, server: String) async {
        isLoading = true
        defer { isLoading = false }
        let result = await service.getNotification(id, server: server)
        if !Task.isCancelled { items = result }
    }
}
