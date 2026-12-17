import Foundation
import FoundationModels

struct AIService {
    var client = APIClient()

    func genAI(input:String,cattype:String,length:String,server:String) async -> (Bool,String?,String?) {
        let genModel = UserDefaults.standard.string(forKey: "genModel") ?? "chatgpt"

        switch genModel {
        case "apple":
            if #available(iOS 26.0, *) {
                return await generateOnDevice(input: input, length: length)
            }
            return (false, "", "iOS version not supported")
        case "chatgpt":
            return await orderChatGPT(to: server, input: input, cattype: cattype, length: length)
        case "deepseek":
            return (false, "", "DeepSeek not implemented")
        default:
            return (false, "", "unknown model")
        }
    }

    @available(iOS 26.0, *)
    private func generateOnDevice(input:String,length:String) async -> (Bool,String?,String?) {

        let instructions = """
                Write a SNS post in cat sounds (meows) within 160 characters. keeping original language.
                example：Convert「お腹が空いた」to「にゃにゃにゃにゃ〜にゃん」
            """

        let model = SystemLanguageModel.default
        let session = LanguageModelSession(instructions: instructions)
        switch model.availability {
        case .available:
            let prompt = """
            \(instructions)

            Iength: \(length)
            Input: \(input)
            Output:
            """
            do {
                let response = try await session.respond(to: prompt)
                let text = String(response.content).trimmingCharacters(in: .whitespacesAndNewlines)
                if text.isEmpty {
                    return (false, "", "Empty response")
                }
                return (true, text, nil)
            } catch {
                return (false,"",error.localizedDescription)
            }
        case .unavailable(.deviceNotEligible):
            return (false,"",String(localized: "intelligence.apple.unsupported"))
        case .unavailable(.appleIntelligenceNotEnabled):
            return (false,"",String(localized: "intelligence.apple.isnotactive"))
        case .unavailable(.modelNotReady):
            return (false,"",String(localized: "intelligence.apple.notready"))
        default:
            return (false,"",String(localized: "intelligence.apple.unknownerror"))
        }
    }

    private func orderChatGPT(to server: String, input: String,cattype:String,length:String) async -> (Bool,String?,String?) {
        let backend = backendSelect()
        guard let encoded = input.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(server)/catpuns\(backend)?input=\(encoded)") else {
            return (false,"","URL error")
        }

        do {
            let (data, response) = try await client.data(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return (false,"","Internal Server error")
            }

            let apiResp = try JSONDecoder().decode(APIResponse<GPTData>.self, from: data)
            if apiResp.success, let response = apiResp.data {
                return(true,response.response,"")
            } else {
                return (false,"",apiResp.error)
            }
        } catch {
            if let urlError = error as? URLError {
                return (false, "", "URLError \(urlError.code.rawValue): \(urlError.localizedDescription)")
            }
            return (false, "", error.localizedDescription)
        }
    }
}
