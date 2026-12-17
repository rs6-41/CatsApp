import Foundation
import SwiftUI

extension String {
    /// 簡体字 → 繁体字
    var toTraditional: String {
        let text = NSMutableString(string: self)
        CFStringTransform(text, nil, "Simplified-Traditional" as NSString, false)
        return text as String
    }

    /// 繁体字 → 簡体字
    var toSimplified: String {
        let text = NSMutableString(string: self)
        CFStringTransform(text, nil, "Traditional-Simplified" as NSString, false)
        return text as String
    }
}
