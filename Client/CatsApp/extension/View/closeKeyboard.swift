import UIKit
import SwiftUI

func closeKeyboard() {
    UIApplication.shared
        .sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
}
