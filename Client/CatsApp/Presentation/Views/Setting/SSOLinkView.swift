import SwiftUI
import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import AuthenticationServices
import CryptoKit


struct SSOLinkView: View {
    @State var services = ["email","apple","google"]
    var body: some View {
        List {
            ForEach(services,id:\.self) { service in
                HStack {
                    Spacer()
                    SSOListContentView(serviceName: service)
                }
            }
        }.navigationTitle(LocalizedStringKey("login.sso.link.title"))
    }
}

#Preview {
    SSOLinkView()
}

struct SSOLink: View {
    @State private var model = LoginViewModel()
    @State var service:String
    @State var email = ""
    @State var password = ""
    @State private var showAlert = false
    @State private var alertMessage:LocalizedStringKey = ""
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing:20) {
            Text(LocalizedStringKey("login.sso.link.title"))
                .font(.title)
                .bold()
            switch service {
            case "email":
                MailFormView(email:$email,password: $password)
                Button(action: {
                    closeKeyboard()
                    Task {
                        await emailLink()
                    }
                }) {
                    Text(LocalizedStringKey("loginbox.login"))
                        .bold()
                        .padding(.horizontal,10)
                        .frame(minWidth:100)
                }.buttonStyle(.borderedProminent)
                    .padding(.top,10)
                
            //case "apple":
            default:
                Text("login.sso.link.error.noprovider")
            }
        }.ignoresSafeArea(.keyboard)
            .keyboardDone()
        .alert(LocalizedStringKey("Error"), isPresented: $showAlert) {
        } message: {
            Text(alertMessage)
        }
    }
    //メール/PW
    func emailLink() async {
        do {
            try await model.link(email, password: password)
            dismiss()
        } catch {
            errorHandle(error as NSError)
        }
    }
    //エラーハンドリング
    func errorHandle(_ error:NSError?) {
        if let error = error as NSError? {
            switch AuthErrorCode(rawValue: error.code) {
            //別のアカウントに接続済み
            case .credentialAlreadyInUse:
                alertMessage = "login.sso.link.error.linkedAccount"
                showAlert = true
            //リンク済みプロパイダ
            case .providerAlreadyLinked:
                alertMessage = "login.sso.link.error.linkedProvider"
                showAlert = true
            //無効なアカウント
            case .invalidCredential:
                alertMessage = "login.sso.link.error.linkedInvalidation"
                showAlert = true
            //ネットワークエラー
            case .networkError:
                alertMessage = "login.sso.link.error.linkedNetworkError"
                showAlert = true
            default:
                alertMessage = "login.sso.link.error.unknown"
                showAlert = true
            }
            return
        }
    }
}
