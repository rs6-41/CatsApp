import UIKit
import SwiftUI

func base64Img(_ image: UIImage) -> String? {
    guard let imageData = image.jpegData(compressionQuality: 1.0) else {
        return nil
    }
    let url = "data:image/png;base64," + imageData.base64EncodedString()
    return url
}
