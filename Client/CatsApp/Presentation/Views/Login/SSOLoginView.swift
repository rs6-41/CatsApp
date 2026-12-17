import SwiftUI
import FirebaseCore
import AuthenticationServices
import CryptoKit
import FirebaseAuth
import GoogleSignIn
import FirebaseAppCheck
import SwiftOTP
import CoreImage.CIFilterBuiltins
import Combine

// MARK: SSOサインインボタン
struct SSOLoginView: View {
    @ObservedObject var user: SessionViewModel
    @Binding var showAlert:Bool
    @Binding var alertMessage:LocalizedStringKey
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @Binding var formWidth:CGFloat
    @AppStorage("offlineDebugMode") var offlineDebugMode = false
    @Binding var newUser:Bool
    
    //機能フラグ
    @AppStorage("flag_account_sso_apple") var flag_account_sso_apple = true
    @AppStorage("flag_account_sso_google") var flag_account_sso_google = true
    
    
    @State private var model = LoginViewModel()
    let relogin:Bool
    @Binding var relogined:Bool
    
    var body: some View {
        VStack() {
            if flag_account_sso_apple {
                SignInWithAppleButton(.signIn) { request in
                    model.prepare(request)
                } onCompletion: { authResults in
                    switch authResults {
                    case .success(let authResults):
                        Task {
                            await signIn(.apple(authResults))
                        }
                    case .failure(let error):
                        alertMessage = LocalizedStringKey(
                            error.localizedDescription
                        )
                        showAlert = true
                    }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 60)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.primary, lineWidth: 1)
                )
                .padding(.bottom,10)
            }
            if flag_account_sso_google {
                Button(action: {
                    Task {
                        guard let presenter = UIApplication.shared.connectedScenes
                                .compactMap({ $0 as? UIWindowScene }).first?.windows.first(where: { $0.isKeyWindow })?.rootViewController else { return }
                            await signIn(.google(presenter))
                    }
                }) {
                    SignInWithGoogleButton(width:$formWidth)
                }
            }
        }
        .frame(maxWidth:formWidth)
        .alert(String(localized:"Error"), isPresented: $showAlert) {
        } message: {
            Text(alertMessage)
        }
    }
    
    private func signIn(_ provider: LoginViewModel.Provider) async {
        do {
            let result = try await model.authenticate(provider, session: user, reauthenticate: relogin, offline: offlineDebugMode)
            if relogin {
                relogined = true
            } else {
                signinType = provider.name
                signinStatus = true
                newUser = result
            }
        } catch {
            alertMessage = LocalizedStringKey(error.localizedDescription)
            showAlert = true
        }
    }
}


struct SignInWithGoogleButton: View {
    @Binding var width:CGFloat
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10.15)
                .fill(Color("google"))
                .frame(height:width*0.17)
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(Color.primary, lineWidth: 1.25)
                )
            HStack {
                Image("google")
                    .resizable()
                    .scaledToFill()
                    .frame(width:25,height:25)
                    .accessibilityIgnoresInvertColors(true)
                Text(String(localized:"login.sso.google.button"))
                    .foregroundStyle(Color.primary)
                    .font(.custom("Roboto",size:22))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(String(localized:"login.sso.google.button"))
    }
}


