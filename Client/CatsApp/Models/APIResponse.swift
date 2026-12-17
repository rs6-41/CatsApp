//共通APIレスポンス
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let datas: [T]?
    let message: String?
    let error: String?
}
