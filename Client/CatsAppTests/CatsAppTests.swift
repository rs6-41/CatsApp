import Foundation
import Testing
#if canImport(CatsApp_DevKit)
@testable import CatsApp_DevKit
#else
@testable import CatsApp
#endif

private final class ResponseStub: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url,
              let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)
        else { return }
        let success = url.host == "success.invalid"
        let body = Data("{\"success\":\(success)}".utf8)
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

@MainActor
struct CatsAppTests {
    @Test func favoriteChangesOnlyOnSuccess() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [ResponseStub.self]
        let session = URLSession(configuration: config)
        defer { session.invalidateAndCancel() }
        let model = PostViewModel(service: PostService(client: APIClient(session: session)))
        let post = try #require(NullPost.first)
        model.configure(post)
        await model.toggle(post, actor: "cat", server: "https://failure.invalid/API")
        #expect(!model.favorites.contains("cat"))
        await model.toggle(post, actor: "cat", server: "https://success.invalid/API")
        #expect(model.favorites.contains("cat"))
        await model.toggle(post, actor: "cat", server: "https://success.invalid/API")
        #expect(!model.favorites.contains("cat"))
        #expect(!model.isUpdating)
    }

    @Test func emptyOTPDoesNotAuthenticate() {
        let model = OTPViewModel()
        #expect(!model.matches("", identifier: ""))
        #expect(!model.matches("", identifier: "test"))
    }
}
