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

class NavigationManager: ObservableObject {
    @Published var path = NavigationPath()
    @Published var resetTrigger = false

    func resetToRoot() {
        path = NavigationPath()
        resetTrigger.toggle()
    }
}

// MARK: ログインページ
struct LoginView: View {
    @ObservedObject var user: SessionViewModel
    @State private var showAlert = false
    @State private var alertMessage:LocalizedStringKey = ""
    @Environment(\.dismiss) private var dismiss
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @State var formWidth:CGFloat = 350.0
    @State var loading = false
    @StateObject private var nav = NavigationManager()
    @Binding var newUser:Bool
    
    //デバッグ
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @AppStorage("devmode") var DevMode = 0
    //機能フラグ
    @AppStorage("flag_account_signup") var flag_account_signup = true
    @AppStorage("flag_account_resetPW") var flag_account_resetPW = true
    
    let relogin:Bool
    @Binding var relogined:Bool
    
    var body: some View {
        NavigationStack(path: $nav.path) {
            ZStack {
                VStack() {
                    //上の余白をNavigationBarItemの幅分調整する
                    if !relogin {
                        Spacer()
                            .frame(height:90)
                    } else {
                        Spacer()
                            .frame(height:30)
                    }
                    LogoView()
                    VStack(spacing:10) {
                        Text(relogin ? LocalizedStringKey("login.title.relogin"):LocalizedStringKey("login.title"))
                            .font(.title)
                            .bold()
                        if relogin {
                            Text("login.description.relogin")
                        }
                    }
                    LoginBoxView(
                        user: user,
                        showAlert: $showAlert,
                        alertMessage: $alertMessage,
                        loading: $loading,
                        newUser: $newUser,
                        relogin: relogin,
                        relogined: $relogined
                    )
  
                    VStack {
                        HStack {
                            if flag_account_signup && !relogin {
                                NavigationLink {
                                SignupView(
                                    user: user,
                                    formWidth: $formWidth, newUser: $newUser
                                )
                            } label: {
                                Text(LocalizedStringKey("login.signup"))
                            }
                        }
                            Spacer()
                            if flag_account_resetPW {
                                NavigationLink {
                                    PWResetView()
                                } label: {
                                    Text(
                                        LocalizedStringKey(
                                            "login.lost_password.button"
                                        )
                                    )
                                }
                            }
                            
                        }.font(.callout)
                    }
                    .padding(.top,8)
                    Divider()
                        .padding(.vertical,5)
                    SSOLoginView(
                        user: user,
                        showAlert: $showAlert,
                        alertMessage: $alertMessage,
                        formWidth: $formWidth,
                        newUser: $newUser,
                        relogin:relogin,
                        relogined:$relogined
                    )
                    if DevMode == 1 && !relogin {
                        Button(action: {
                            offlineDebugMode = true
                            dismiss()
                        }) {
                            Text("debug.bypass")
                        }
                        .padding(.top)
                    }
                    Spacer()
                    VStack {
                        TermsView(text: LocalizedStringKey("terms.and.privacy"))
                        if DevMode != 0 {
                            Text("debug.prototype_message")
                                .padding(.bottom,10)
                                .foregroundColor(.gray)
                        }
                    }.padding(.vertical)
                        .font(.footnote)
                    Spacer()
                        .frame(height:10)
                }
                .toolbar {
                    if relogin {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(action: {
                                dismiss()
                            }) {
                                if #available(iOS 26.0, macOS 26.0, macCatalyst 26.0, *) {
                                    Image(systemName:"xmark")
                                } else {
                                    Text(LocalizedStringKey("close"))
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .frame(maxWidth:formWidth)
                .alert(LocalizedStringKey("Error"), isPresented: $showAlert) {
                } message: {
                    Text(alertMessage)
                }
                .onChange(of: user.userIdentifier) {
                    if !relogin && user.userIdentifier != nil {
                        dismiss()
                    }
                }
                
                if loading {
                    LoadingView()
                }
            }.ignoresSafeArea(.keyboard)
        }
        .id(nav.resetTrigger)
        .environmentObject(nav)
        .navigationViewStyle(.stack)
    }
}

#Preview {
    LoginView(user: SessionViewModel.previewData,newUser:.constant(false),relogin:false, relogined: .constant(false))
}



// MARK: ログインフォーム
struct LoginBoxView: View {
    @State private var model = LoginViewModel()
    @ObservedObject var user: SessionViewModel
    @State var email:String = ""
    @State var password:String = ""
    @State private var UIDtp: String = ""
    @State private var UIDtp512: String = ""
    @Binding var showAlert:Bool
    @Binding var alertMessage:LocalizedStringKey
    @Binding var loading:Bool
    @State var openOTP = false
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @Binding var newUser:Bool
    let relogin:Bool
    @Binding var relogined:Bool
    
    var body: some View {
        VStack {
            MailFormView(email:$email,password: $password)
            Button(action: {
                closeKeyboard()
                signIn()
            }) {
                Text(LocalizedStringKey("loginbox.login"))
                    .bold()
                    .padding(.horizontal,10)
                    .frame(minWidth:100)
            }.buttonStyle(.borderedProminent)
                .padding(.top,10)
                .navigationDestination(isPresented: $openOTP) {
                    OTPLoginView(user: user, UIDtp: $UIDtp, UIDtp512: $UIDtp512, newUser: $newUser, relogin: relogin, relogined: $relogined)
                }
        }.ignoresSafeArea(.keyboard)
            .keyboardDone()
    }
    
    func signIn() {
        Task {
            loading = true
            defer { loading = false }
            if await model.email(email, password: password, register: false) {
                UIDtp = model.identifier
                UIDtp512 = model.identifier512
                openOTP = true
            } else {
                alertMessage = model.message
                showAlert = true
            }
        }
    }
}

struct PWResetView: View {
    @State private var model = LoginViewModel()
    @State private var showAlert = false
    @State private var alertMessage:LocalizedStringKey = ""
    @Environment(\.dismiss) private var dismiss
    @State var email = ""
    @State var success = false
    var body: some View {
        VStack(spacing: 20) {
            LogoView()
            Text(LocalizedStringKey("login.forgot.title"))
                .font(.title)
                .bold()
            Text(LocalizedStringKey("login.forgot.description"))
                .foregroundStyle(.gray)
            TextField(LocalizedStringKey("login.forgot.mail"), text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .textInputAutocapitalization(.never)
                .padding(.bottom,10)
                .disabled(success)
                .keyboardDone()
            
            if success {
                HStack {
                    Symbol(systemName: "checkmark")
                    Text(LocalizedStringKey("login.forgot.success"))
                }.foregroundStyle(.green)
                Button(action: {
                    dismiss()
                }) {
                    Text(LocalizedStringKey("login.forgot.backtop"))
                        .bold()
                        .padding(.horizontal,10)
                        .frame(minWidth:100)
                }.buttonStyle(.borderedProminent)
            } else {
                Button(action: {
                    sendReset(email)
                }) {
                    Text(LocalizedStringKey("login.forgot.sendmail"))
                        .bold()
                        .padding(.horizontal,10)
                        .frame(minWidth:100)
                }.buttonStyle(.borderedProminent)
                    .disabled(email.isEmpty)
            }
            Spacer()
        }.ignoresSafeArea(.keyboard)
        .frame(maxWidth:350)
    }
    func sendReset(_ mail: String) {
        Task {
            success = await model.reset(mail)
            if !success {
                alertMessage = model.message
                showAlert = true
            }
        }
    }
}

// MARK: OTP認証（ログイン）

struct OTPLoginView: View {
    @ObservedObject var user: SessionViewModel
    @Binding var UIDtp: String
    @Binding var UIDtp512: String
    @State private var model = OTPViewModel()
    @State var typeCode: String = ""
    @State var checkedOTP = false
    @State var showAlert = false
    @State var alertMessage:LocalizedStringKey = ""
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @AppStorage("userIdentifier512") var userIdentifier512: String = ""
    @Binding var newUser:Bool
    let relogin:Bool
    @Binding var relogined:Bool
    @Environment(\.dismiss) private var dismiss

    
    var body: some View {
        VStack(spacing: 20) {
            LogoView()
            Text(LocalizedStringKey("login.otp.title"))
                .font(.title)
                .bold()
            Text(LocalizedStringKey("login.otp.description"))
                .foregroundStyle(.gray)
            TextField(LocalizedStringKey("login.otp.form"),text: $typeCode)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .disableAutocorrection(true)
                .textInputAutocapitalization(.never)
                .padding(.bottom,5)
                .keyboardDone()
            Button(action: {
                if model.matches(typeCode, identifier: UIDtp) {
                    if !relogin {
                        if UIDtp.isEmpty {
                            alertMessage = "login.user_notfound"
                            showAlert = true
                            return
                        }
                        user.userIdentifier = UIDtp
                        userIdentifier512 = UIDtp512
                        UserDefaults.standard.set(UIDtp, forKey: "ssohash")
                        checkedOTP = true
                        signinType = "email"
                        signinStatus = true
                        getUser()
                    } else {
                        relogined = true
                        print("退会処理：再ログイン完了")
                    }
                } else {
                    alertMessage = "login.otp.missCode"
                    showAlert = true
                }
            }) {
                Text("login.otp.send")
            }.buttonStyle(.borderedProminent)
                .padding(.top,10)
                .alert(LocalizedStringKey("Error"), isPresented: $showAlert) {
                } message: {
                    Text(alertMessage)
                }
            Button("login.otp.reload") {
                typeCode = ""
            }
            Spacer()
        }.ignoresSafeArea(.keyboard)
        .frame(maxWidth:350)
        .onDisappear() {
            if !checkedOTP && !relogin {
                user.userIdentifier = nil
                user.userInfo = NullUser
                do {
                    try user.signOut()
                } catch {
                    
                }
            }
        }
    }
    func getUser() {
        Task {
            let result = await user.loadAccount(signinStatus: signinStatus, offlineDebugMode: offlineDebugMode)

            // Existing user: populate userInfo.
            if let info = result.0 {
                user.userInfo = info
            } else {
                // New user (profile not created yet): keep session, but don't crash.
                // Leave userInfo as-is (or NullUser), and trigger the new-user flow.
                if result.1 {
                    user.userInfo = NullUser
                }
            }

            if result.1 {
                newUser = true
            }
        }
    }
}
// MARK: ロゴ
struct LogoView: View {
    //デバッグ
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @AppStorage("devmode") var DevMode = 0
    var body: some View {
        HStack {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(height:50)
                .accessibilityIgnoresInvertColors(true)
            VStack(alignment: .leading,spacing:-3) {
                Text(LocalizedStringKey("CatsApp"))
                    .font(.largeTitle)
                    .bold()
                ZStack {
                    if DevMode == 1 {
                        Text(LocalizedStringKey("DevKit"))
                    } else if DevMode == 2 {
                        Text(LocalizedStringKey("Beta"))
                    } else if DevMode == 3 {
                        Text(LocalizedStringKey("CBT"))
                    } else {
                        Text(LocalizedStringKey("subtitle"))
                    }
                }
                    .font(.callout)
                    .fontWeight(.black)
            }
        }.padding(.bottom,25)
    }
}

struct HeaderLogoView: View {
    var body: some View {
        HStack {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(height:25)
                .accessibilityIgnoresInvertColors(true)
            Text(LocalizedStringKey("CatsApp"))
                .bold()
        }.accessibilityHidden(true)
    }
}

