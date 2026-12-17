import Foundation

struct AccountService {
    var client = APIClient()

    func accountInfo(_ ssohash: String, server: String) async -> User? {

        guard let encoded = ssohash.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return nil
        }
        guard let url = URL(string: "\(server)/get_user?ssohash=\(encoded)") else {
            return nil
        }

        do {
            let (data, response) = try await client.data(from: url)

            guard let http = response as? HTTPURLResponse else {
                print("getUser: ❌ no HTTPURLResponse")
                return nil
            }
            guard http.statusCode == 200 else {
                print("getUser: ❌ status=", http.statusCode)
                if let body = String(data: data, encoding: .utf8) {
                    print("getUser: body=", body)
                }
                return nil
            }

            let apiResp = try JSONDecoder().decode(APIResponse<User>.self, from: data)
            if apiResp.success, let user = apiResp.data {
                return user
            } else {
                print("getUser: ❌ apiResp.success=", apiResp.success, " dataNil=", apiResp.data == nil)
                if let body = String(data: data, encoding: .utf8) {
                    print("getUser: body=", body)
                }
                return nil
            }
        } catch {
            print("getUser: ❌ error=", error)
            return nil
        }
    }

    func delUser(ssohash: String, _ server: String) async -> Bool? {
        let backend = backendSelect()

        guard let url = URL(string: "\(server)/del_user\(backend)") else {
            return nil
        }

        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "ssohash", value: ssohash)
        ]
        let bodyString = components.percentEncodedQuery ?? "ssohash="
        let bodyData = Data(bodyString.utf8)

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded; charset=UTF-8",
                     forHTTPHeaderField: "Content-Type")
        req.httpBody = bodyData
        req.timeoutInterval = 15

        do {
            let (data, response) = try await client.data(for: req)

            guard let http = response as? HTTPURLResponse else { return nil }
            guard (200...299).contains(http.statusCode) else { return nil }
            struct DelUserResponse: Decodable {
                let success: Bool
                let message: String?
            }
            let decoded = try JSONDecoder().decode(DelUserResponse.self, from: data)
            return decoded.success
        } catch {
            return nil
        }
    }

    func deviceTokenUpdate(deviceToken: String,ssohash:String, _ server:String) async -> Bool {
        let backend = backendSelect()
        guard !deviceToken.isEmpty, !ssohash.isEmpty,
              let url = URL(string: "\(server)/deviceToken\(backend)") else { return false }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data("deviceToken=\(formURLEncode(deviceToken))&ssohash=\(formURLEncode(ssohash))".utf8)
        do {
            let (data, response) = try await client.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return false }
            return try JSONDecoder().decode(APIResponse<DeviceTokenResponse>.self, from: data).success
        } catch {
            return false
        }
    }

    func checkServer(_ server: String) async -> (Bool, Bool, CheckMessage?) {
        let backend = backendSelect()

        guard let url = URL(string: "\(server)\(backend)/check") else {
            print("checkServer：❌ URLが無効です")
            return (false, false, nil)
        }
        print("checkServer：", url)

        do {
            let (data, response) = try await client.data(from: url)

            // HTTPレスポンスを確認
            guard let http = response as? HTTPURLResponse else {
                print("checkServer：❌ HTTPレスポンスが取得できません")
                return (false, false, nil)
            }

            guard (200..<300).contains(http.statusCode) else {
                print("checkServer：❌ HTTPエラーコード", http.statusCode)
                if let body = String(data: data, encoding: .utf8) {
                    print("RAW RESPONSE:", body.prefix(200))
                }
                return (false, false, nil)
            }

            guard http.value(forHTTPHeaderField: "Content-Type")?.contains("application/json") == true else {
                print("checkServer：❌ JSONではありません")
                return (false, false, nil)
            }

            let apiResp = try JSONDecoder().decode(CheckResponse<CheckMessage>.self, from: data)
            print("checkServer：", apiResp.status)
            print("checkServer：", apiResp.message?.ja ?? "")
            return (true, apiResp.status, apiResp.message)

        } catch {
            print("checkServer：❌ Error fetching posts:", error)
            return (false, false, nil)
        }
    }
}
