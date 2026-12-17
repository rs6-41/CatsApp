import Foundation
import SwiftUI

@Observable
final class LanguageState {
    var type: LanguageType = .system
}

enum LanguageType: CaseIterable {
    case system, en, ja, chs, cht
    
    var locale: Locale {
        switch self {
        case .system: Locale.current
        case .en: Locale(identifier: "en")
        case .ja: Locale(identifier: "ja")
        case .chs: Locale(identifier: "zh-Hans")
        case .cht: Locale(identifier: "zh-Hant")
        }
    }
}
