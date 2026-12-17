import Foundation
import UIKit
import Photos

struct ImageService {
    var client = APIClient()

    func uploadImage(imageData: Data, fileName: String,server: String) async -> (Bool, String) {
        let backend = backendSelect()
        let url = URL(string: "\(server)/upload_image\(backend)")!
        print("uploadimage:",url)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var sendData = imageData

        if let originalImage = UIImage(data: imageData) {
            let maxSize: CGFloat = 800
            let width = originalImage.size.width
            let height = originalImage.size.height
            let scale = min(maxSize / max(width, height), 1)

            let newSize = CGSize(width: width * scale, height: height * scale)
            UIGraphicsBeginImageContextWithOptions(newSize, true, 1.0)
            originalImage.draw(in: CGRect(origin: .zero, size: newSize))
            let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()

            if let resized = resizedImage,
               let jpegData = resized.jpegData(compressionQuality: 0.9) {
                sendData = jpegData
            }
        }

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(sendData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        do {
            let (data, _) = try await client.data(for: request)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let success = json["success"] as? Bool,
               let url = json["url"] as? String,
               success == true {print("uploadimage:\n",json)
                print("uploadimage:",url)
                return (true, url)
            } else {
                return (false, "invalid response")
            }
        } catch {
            print("uploadimage:",error.localizedDescription)
            return (false, error.localizedDescription)
        }
    }
}

extension ImageService {
    enum SaveError: Error { case permission }

    func download(_ url: URL) async throws -> UIImage {
        let (data, response) = try await client.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
              let image = UIImage(data: data) else { throw URLError(.cannotDecodeContentData) }
        return image
    }

    func saveToLibrary(_ address: String) async throws {
        guard let url = URL(string: address) else { throw URLError(.badURL) }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { throw SaveError.permission }
        let image = try await download(url)
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }
    }
}
