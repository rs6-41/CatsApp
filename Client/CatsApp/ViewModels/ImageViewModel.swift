import SwiftUI

@MainActor @Observable
final class ImageViewModel {
    private let images = ImageService()
    var saved = false
    var showAlert = false
    private(set) var message: LocalizedStringKey = ""

    func save(_ address: String) async {
        do {
            try await images.saveToLibrary(address)
            saved = true
        } catch {
            message = error is ImageService.SaveError ? "saveImage.request.authority" : "saveImage.error"
            showAlert = true
        }
    }
}
