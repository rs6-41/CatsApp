import Foundation

struct NotificationService {
    var client = APIClient()

    func getNotification(_ id: String, server:String) async -> [NotificationData] {
        let backend = backendSelect()
        guard let encoded = id.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(server)/get_notification\(backend)?id=\(encoded)") else {
            return []
        }

        do {
            print("getNotification:", url)
            let (data, response) = try await client.data(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return []
            }

            let apiResp = try JSONDecoder().decode(APIResponse<NotificationData>.self, from: data)
            if apiResp.success, let notification = apiResp.datas {
                // IDを整数に変換して大きい順にソート
                return notification.sorted { Int($0.id) ?? 0 > Int($1.id) ?? 0 }
            } else {
                return []
            }
        } catch {
            return []
        }
    }
}
