import UIKit
import Observation

@MainActor @Observable
final class OTPViewModel {
    private let service = OTPService()
    private(set) var url: URL?
    private(set) var image: UIImage?
    private(set) var secret = ""

    func enroll(_ identifier: String) {
        let enrollment = service.enrollment(identifier: identifier)
        url = enrollment?.url
        image = enrollment?.image
        secret = enrollment?.secret ?? ""
    }

    func matches(_ input: String, identifier: String) -> Bool {
        guard input.count == 6, !identifier.isEmpty else { return false }
        return input == service.generateCode(identifier)
    }
}
