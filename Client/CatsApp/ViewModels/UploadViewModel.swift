import SwiftUI
import PhotosUI

@MainActor @Observable
final class UploadViewModel {
    private let posts: PostService
    private let images: ImageService
    private let generator: AIService

    convenience init() { self.init(posts: PostService(), images: ImageService(), generator: AIService()) }

    init(posts: PostService, images: ImageService, generator: AIService) {
        self.posts = posts
        self.images = images
        self.generator = generator
    }

    private(set) var loading = false
    private(set) var isUploaded = false
    private(set) var isUploadError = false
    var title = ""
    var description = ""
    var selectionCatValue = 0
    var selectedImages: [UIImage] = []
    var ai = false
    var showAlert = false
    var alertMessage: LocalizedStringKey = ""
    private let postID = UUID().uuidString

    func select(_ items: [PhotosPickerItem]) async {
        var result: [UIImage] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                result.append(image)
            }
        }
        if !Task.isCancelled { selectedImages = result }
    }

    private func fail(_ message: LocalizedStringKey) {
        alertMessage = message
        showAlert = true
        isUploadError = true
    }

    func submit(accountID: String, identifier: String, server: String) async {
        guard !loading, !isUploaded else { return }
        isUploadError = false
        guard !title.isEmpty, !selectedImages.isEmpty else {
            let field: LocalizedStringKey = title.isEmpty ? "upload.title" : "upload.image"
            return fail("upload.error.request: \(localizedString(field))")
        }
        loading = true
        defer { loading = false }

        var uploadedURLs: [String] = []
        for (index, image) in selectedImages.enumerated() {
            guard let data = image.jpegData(compressionQuality: 1) else { return fail("upload.form.convertError") }
            let name = "\(accountID)_\(postID)_\(index + 1).jpg"
            let (success, url) = await images.uploadImage(imageData: data, fileName: name, server: server)
            guard success else { return fail("upload.error.uperror") }
            uploadedURLs.append(url)
        }

        let cat = NSLocalizedString("cat.name.\(selectionCatValue)", tableName: "CatNames", comment: "")
        let (ok, short, titleError) = await generator.genAI(input: description, cattype: cat, length: "Short", server: server)
        guard ok else { return fail(LocalizedStringKey(titleError ?? "error")) }
        let (converted, text, bodyError) = await generator.genAI(input: description, cattype: cat, length: "Normal", server: server)
        guard converted else { return fail(LocalizedStringKey(bodyError ?? "error")) }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        let newPost = UPPost(id: accountID, postID: postID, title: title, catpunsTitle: short ?? "",
                             description: description, catpuns: text ?? "", imageURL: uploadedURLs,
                             date: formatter.string(from: Date()), favorite: [], hidden: false,
                             cattype: selectionCatValue, ai: ai, delkey: identifier)

        let titleCheck = await posts.wordCheck(title, server: server)
        let descriptionCheck = await posts.wordCheck(description, server: server)
        guard titleCheck?.judge == true, descriptionCheck?.judge == true else {
            var reason = ""
            if let value = titleCheck?.reason, !value.isEmpty { reason += String(localized: "title:\(value)") }
            if let value = descriptionCheck?.reason, !value.isEmpty { reason += String(localized: "description:\(value)") }
            if reason.isEmpty { reason = String(localized: "serverError") }
            return fail("upload.error.word:\(reason)")
        }
        guard await posts.uploadPost(to: server, post: newPost) else { return fail("upload.error.uperror") }
        isUploaded = true
    }
}
