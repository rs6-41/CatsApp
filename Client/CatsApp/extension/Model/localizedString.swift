import SwiftUI

func localizedString(_ key: LocalizedStringKey) -> String {
    let mirror = Mirror(reflecting: key)
    if let value = mirror.children.first(where: { $0.label == "key" })?.value as? String {
        return NSLocalizedString(value, comment: "")
    }
    return ""
}
