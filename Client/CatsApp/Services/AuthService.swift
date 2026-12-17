import AuthenticationServices
import CryptoKit
import FirebaseAuth
import FirebaseCore
import GoogleSignIn

@MainActor
final class AuthService {
    private var nonce: String?

    func prepare(_ request: ASAuthorizationAppleIDRequest) {
        let value = randomNonceString()
        nonce = value
        request.requestedScopes = [.email]
        request.nonce = sha256(value)
    }

    func apple(_ authorization: ASAuthorization, reauthenticate: Bool) async throws -> String {
        guard let apple = authorization.credential as? ASAuthorizationAppleIDCredential,
              let nonce, let data = apple.identityToken,
              let token = String(data: data, encoding: .utf8) else { throw URLError(.userAuthenticationRequired) }
        let credential = OAuthProvider.appleCredential(withIDToken: token, rawNonce: nonce, fullName: apple.fullName)
        return try await signIn(credential, reauthenticate: reauthenticate)
    }

    func google(presenter: UIViewController, reauthenticate: Bool) async throws -> String {
        guard let clientID = FirebaseApp.app()?.options.clientID else { throw URLError(.badServerResponse) }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
        guard let token = result.user.idToken?.tokenString else { throw URLError(.userAuthenticationRequired) }
        let credential = GoogleAuthProvider.credential(withIDToken: token, accessToken: result.user.accessToken.tokenString)
        return try await signIn(credential, reauthenticate: reauthenticate)
    }

    private func signIn(_ credential: AuthCredential, reauthenticate: Bool) async throws -> String {
        if reauthenticate {
            guard let current = Auth.auth().currentUser else { throw URLError(.userAuthenticationRequired) }
            _ = try await current.reauthenticate(with: credential)
            return current.uid
        }
        return try await Auth.auth().signIn(with: credential).user.uid
    }

    func email(_ address: String, password: String, register: Bool) async throws -> String? {
        let result: AuthDataResult
        if register {
            result = try await Auth.auth().createUser(withEmail: address, password: password)
        } else {
            result = try await Auth.auth().signIn(withEmail: address, password: password)
        }
        if register || !result.user.isEmailVerified {
            Auth.auth().useAppLanguage()
            try await result.user.sendEmailVerification()
            if !register { return nil }
        }
        return result.user.uid
    }

    func reset(_ address: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: address)
    }

    func link(_ address: String, password: String) async throws {
        guard let user = Auth.auth().currentUser else { throw URLError(.userAuthenticationRequired) }
        _ = try await user.link(with: EmailAuthProvider.credential(withEmail: address, password: password))
    }

    func deleteCurrentUser() async throws { try await Auth.auth().currentUser?.delete() }
    func signOut() throws { try Auth.auth().signOut() }

    private func randomNonceString(_ length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(
            kSecRandomDefault,
            randomBytes.count,
            &randomBytes
        )
        if errorCode != errSecSuccess {
            fatalError(
                "Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)"
            )
        }

        let charset: [Character] =
        Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")

        let nonce = randomBytes.map { byte in
            // Pick a random character from the set, wrapping around if needed.
            charset[Int(byte) % charset.count]
        }

        return String(nonce)
    }

}

//ハッシュ関数
func sha256(_ input: String) -> String {
    let inputData = Data(input.utf8)
    let hashedData = SHA256.hash(data: inputData)
    let hashString = hashedData.compactMap {
        String(format: "%02x", $0)
    }.joined()

    return hashString
}

func sha512(_ input: String) -> String {
    let inputData = Data(input.utf8)
    let hashedData = SHA512.hash(data: inputData)
    let hashString = hashedData.compactMap {
        String(format: "%02x", $0)
    }.joined()

    return hashString
}
