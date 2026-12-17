import Foundation

func formURLEncode(_ string: String) -> String {
    let unreserved = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    let allowed = CharacterSet(charactersIn: unreserved)
    return string.addingPercentEncoding(withAllowedCharacters: allowed)?
        .replacingOccurrences(of: " ", with: "%20") ?? ""
}
