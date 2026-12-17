import Foundation

protocol PostLoading {
    func fetch(_ query: PostQuery) async -> [Post]?
}

struct PostService: PostLoading {
    var client = APIClient()

    func fetch(_ query: PostQuery) async -> [Post]? {
        guard var components = URLComponents(string: query.server + "/get_post" + backendSelect()) else { return nil }
        var queryItems: [URLQueryItem] = []

        if let postID = query.postID, !postID.isEmpty {
            queryItems.append(URLQueryItem(name: "postID", value: postID))

        } else if let id = query.author, !id.isEmpty {
            queryItems.append(URLQueryItem(name: "id", value: id))
        }
        if let sortType = query.columns, !sortType.isEmpty {
            queryItems.append(URLQueryItem(name: "sortType", value: sortType))
        } else {
            queryItems.append(URLQueryItem(name: "sortType", value: "title,description"))
        }
        if let sortText = query.text, !sortText.isEmpty {
            queryItems.append(URLQueryItem(name: "sortText", value: sortText))
        }

        components.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components.url else {
            print("❌ URL生成に失敗")
            return nil
        }

        do {
            let (data, response) = try await client.data(from: url)
            guard let http = response as? HTTPURLResponse else {
                print("❌ HTTPレスポンス不正")
                return nil
            }
            if !(200...299).contains(http.statusCode) {
                return nil
            }

            let apiResp = try JSONDecoder().decode(APIResponse<Post>.self, from: data)
            if apiResp.success != true {
                return nil
            }
            let posts = apiResp.datas ?? (apiResp.data.map { [$0] }) ?? []

            let sorted = posts.sorted { (p1, p2) in
                let d1 = p1.dateValue ?? Date.distantPast
                let d2 = p2.dateValue ?? Date.distantPast
                if d1 != d2 { return d1 > d2 }
                if p1.postID != p2.postID { return p1.postID > p2.postID }
                return p1.id > p2.id
            }

            return sorted
        } catch {
            print("❌ getPosts error:", error)
            return nil
        }
    }

    func favPost(postID: String,userID: String,cancel: Bool,toUserID:String?, _ server:String) async -> Bool {
        let backend = backendSelect()
        var stringcancel = "false"
        if cancel {
            stringcancel = "true"
        }
        guard let encodedpostID = postID.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let encodeduserID = userID.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let encodecancel = stringcancel.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let toUserID = toUserID ?? "".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(server)/fav_post\(backend)?postID=\(encodedpostID)&userID=\(encodeduserID)&cancel=\(encodecancel)&toUserID=\(toUserID)") else {
            return false
        }

        do {
            let (data, response) = try await client.data(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return false
            }

            let apiResp = try JSONDecoder().decode(APIResponse<Profile>.self, from: data)
            return apiResp.success
        } catch {
            return false
        }
    }

    func deletePost(key: String, _ server:String) async -> String? {
        let backend = backendSelect()
        guard let encoded = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(server)/delete_post\(backend)?delkey=\(encoded)") else {
            return "error.connect"
        }

        do {
            let (data, response) = try await client.data(from: url)
            guard let http = response as? HTTPURLResponse else {
                return "error.connect"
            }
            if http.statusCode != 200 {
                return "\(http.statusCode)"
            }

            let apiResp = try JSONDecoder().decode(APIResponse<Profile>.self, from: data)
            if !apiResp.success, let message = apiResp.message {
                return message
            } else {
                return nil
            }
        } catch {
            return "error.internal"
        }
    }

    func uploadPost(to server: String, post: UPPost) async -> Bool {
        let backend = backendSelect()
        guard let url = URL(string: "\(server)/up_post\(backend)") else {
            return false
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let jsonData = try encoder.encode(post)
            request.httpBody = jsonData
            let (data, response) = try await client.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("⚠️ サーバーエラー: \((response as? HTTPURLResponse)?.statusCode ?? -1)")
                return false
            }

            let result = try JSONDecoder().decode(UploadResponse.self, from: data)
            return result.success
        } catch {
            print("❌ 通信エラー:", error)
            return false
        }
    }

    func wordCheck(_ text: String, server:String) async -> WordCheckResponse? {
        let backend = backendSelect()
        guard let encoded = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(server)/NGword\(backend)?word=\(encoded)") else {
            return nil
        }

        do {
            let (data, response) = try await client.data(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return nil
            }

            let apiResp = try JSONDecoder().decode(APIResponse<WordCheckResponse>.self, from: data)
            if apiResp.success, let response = apiResp.data {
                return response
            } else {
                return WordCheckResponse(judge: false,reason: "server.error")
            }
        } catch {
            return WordCheckResponse(judge: false,reason: "server.error")
        }
    }
}
