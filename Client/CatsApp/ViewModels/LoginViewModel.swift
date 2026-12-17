import SwiftUI
import AuthenticationServices

@MainActor @Observable
final class LoginViewModel {
    enum Provider {
        case apple(ASAuthorization)
        case google(UIViewController)

        var name: String {
            switch self {
            case .apple: "apple"
            case .google: "google"
            }
        }
    }

    private let service = AuthService()
    private(set) var message: LocalizedStringKey = ""
    private(set) var identifier = ""
    private(set) var identifier512 = ""

    func prepare(_ request: ASAuthorizationAppleIDRequest) {
        service.prepare(request)
    }

    /// 初回サインインでプロフィール作成が必要な場合に true を返す。
    func authenticate(_ provider: Provider, session: SessionViewModel, reauthenticate: Bool, offline: Bool) async throws -> Bool {
        let uid: String
        switch provider {
        case .apple(let result):
            uid = try await service.apple(result, reauthenticate: reauthenticate)
        case .google(let presenter):
            uid = try await service.google(presenter: presenter, reauthenticate: reauthenticate)
        }
        guard !reauthenticate else { return false }
        session.userIdentifier = sha256(uid)
        session.userIdentifier512 = sha512(uid)
        UserDefaults.standard.set(session.userIdentifier, forKey: "ssohash")
        UserDefaults.standard.set(session.userIdentifier512, forKey: "userIdentifier512")
        let (info, needsProfile) = await session.loadAccount(signinStatus: true, offlineDebugMode: offline)
        if let info { session.userInfo = info }
        return needsProfile
    }

    func email(_ address: String, password: String, register: Bool) async -> Bool {
        do {
            guard let uid = try await service.email(address, password: password, register: register) else {
                message = "login.verify_email_sent"
                return false
            }
            identifier = sha256(uid)
            identifier512 = sha512(uid)
            return true
        } catch {
            message = loginMessage(error.localizedDescription)
            return false
        }
    }

    func link(_ address: String, password: String) async throws {
        try await service.link(address, password: password)
    }

    func reset(_ address: String) async -> Bool {
        do {
            try await service.reset(address)
            return true
        } catch {
            message = loginMessage(error.localizedDescription)
            return false
        }
    }
}

// MARK: Firebaseのエラーハンドリング
func loginMessage(_ error:String) -> LocalizedStringKey {
    print("エラー:",error)
    switch error {
        ///新規登録
        //メールアドレスの形式が不正
    case "The email address is badly formatted.":return "Signup.error.email_badly_formatted"
        //メールアドレス登録済み
    case "The email address is already in use by another account.":return "Signup.error.email_already_in_use"
        //パスワードが6文字未満
    case "The password must be 6 characters long or more.": return "Signup.error.weak_password"
        //内部エラー
    case "An internal error has occurred, print and inspect the error details for more information.": return "Signup.error.internal"

        ///ログイン
        //存在しないメールアドレス
    case "There is no user record corresponding to this identifier. The user may have been deleted.": return "Signup.error.user_not_found"
        //パスワードが間違っている
    case "The password is invalid or the user does not have a password.": return "Signup.error.wrong_password"
        //資格情報が不正
    case "The supplied auth credential is malformed or has expired.": return "Signup.error.invalid_credential"
        //キャンセルされた
    case "The user canceled the sign-in flow.": return "Signin.callback_canceled"
        //凍結アカウント
    case "The user account has been disabled by an administrator.": return "Signin.blocked"

        ///不明
    default: return LocalizedStringKey(error)
    }
}
