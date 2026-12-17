import Foundation

func backendSelect() -> String {
    let backendType = UserDefaults.standard.string(forKey: "backendType") ?? ""
    return backendType
}
