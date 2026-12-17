import Foundation

/// URLSession を差し替えて、実サーバーを使用せずに各 Service を検証できる。
struct APIClient {
    let session: URLSession
    init(session: URLSession = .shared) { self.session = session }

    func data(from url: URL) async throws -> (Data, URLResponse) {
        try await data(for: URLRequest(url: url))
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try Task.checkCancellation()
        let result = try await session.data(for: request)
        try Task.checkCancellation()
        return result
    }
}
