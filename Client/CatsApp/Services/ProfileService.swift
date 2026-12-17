import Foundation

struct ProfileService {
    var client = APIClient()

    func getProfile(_ id: String, server:String) async -> Profile? {
        let backend = backendSelect()
        guard let encoded = id.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(server)/get_profile\(backend)?id=\(encoded)") else {
            return nil
        }

        do {
            let (data, response) = try await client.data(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return nil
            }

            let apiResp = try JSONDecoder().decode(APIResponse<Profile>.self, from: data)
            if apiResp.success, let profile = apiResp.data {
                return profile
            } else {
                return nil
            }
        } catch {
            return nil
        }
    }

    func editProfile(
        ssohash: String,
        id: String,
        deviceToken: String,
        displayname: String,
        icon: String,
        profile: String,
        _ server: String
    ) async -> ProfileSaveResult {
        let backend = backendSelect()
        let endpoint = "/edit_profile\(backend)"
        guard let url = URL(string: server + endpoint) else {
            print("editProfile: invalid URL")
            return .failed
        }

        print("editProfile:", url)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
        request.setValue("no-cache", forHTTPHeaderField: "Pragma")
        request.setValue("0", forHTTPHeaderField: "Expires")

        // 文字列のエンコード
        let params: [String: String] = [
            "ssohash": ssohash,
            "id": id,
            "deviceToken": deviceToken,
            "displayname": displayname,
            "icon": icon,
            "profile": profile
        ]

        let cleanParams = params.mapValues { value -> String in
            let noNewline = value.replacingOccurrences(of: "\n", with: "")
            return formURLEncode(noNewline)
        }

        let bodyString = cleanParams
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")

        request.httpBody = bodyString.data(using: .utf8)

        do {
            print("editProfile: request sent")
            let (data, response) = try await client.data(for: request)
            guard let http = response as? HTTPURLResponse else { return .failed }
            if http.statusCode == 409 { return .conflict }
            guard http.statusCode == 200,
                  let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  json["success"] as? Bool == true else { return .failed }
            return .saved
        } catch {
            return .failed
        }
    }
}
