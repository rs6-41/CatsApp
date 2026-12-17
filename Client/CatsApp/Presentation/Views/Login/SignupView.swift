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

// MARK: 新規登録ページ
struct SignupView: View {
    @State private var model = LoginViewModel()
    @ObservedObject var user: SessionViewModel
    @Environment(\.dismiss) private var dismiss
    @State var email:String = ""
    @State var password:String = ""
    @State var UIDtp:String?
    @Binding var formWidth:CGFloat
    @State var showAlert = false
    @State var alertTitle:LocalizedStringKey = ""
    @State var alertMessage:LocalizedStringKey = ""
    @State var loading = false
    @State var openOTP = false
    @State var isTermsAgree = false
    @Binding var newUser:Bool
    
    var body: some View {
        ZStack {
            VStack {
                LogoView()
                Text(String(localized:"Signup.title"))
                    .font(.title)
                    .bold()
                MailFormView(email:$email,password: $password)
                    HStack() {
                        Toggle("",isOn: $isTermsAgree)
                            .labelsHidden()
                            .toggleStyle(.checkBox)
                        TermsView(text: LocalizedStringKey("agree.terms.and.privacy"))
                            .onTapGesture {
                                isTermsAgree.toggle()
                            }
                    }.padding(.top,5)
                Button(action: {
                    if isTermsAgree {
                        closeKeyboard()
                        signUp()
                    } else {
                        alertTitle = "Signup.terms.request"
                        alertMessage = "Signup.terms.request.message"
                        showAlert = true
                    }
                }) {
                    Text(String(localized:"Signup.join"))
                        .lineLimit(1)
                        .bold()
                        .padding(.horizontal,10)
                        .frame(width:80)
                }.buttonStyle(.borderedProminent)
                    .padding(.top,10)
                Divider()
                    .padding(.vertical,10)
                SSOLoginView(
                    user: user,
                    showAlert: $showAlert,
                    alertMessage: $alertMessage,
                    formWidth: $formWidth,
                    newUser: $newUser,
                    relogin:false,
                    relogined:.constant(false)
                )
                Spacer()
            }.ignoresSafeArea(.keyboard)
                .keyboardDone()
            .frame(maxWidth:350)
            
            .navigationDestination(isPresented: $openOTP) {
                OTPSignupView(user: user,UIDtp:$UIDtp)
            }
            .alert(String(localized:"Error"), isPresented: $showAlert) {
            } message: {
                Text(alertMessage)
            }
            if loading {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(2)
            }
        }
    }
    
    func signUp() {
        Task {
            loading = true
            defer { loading = false }
            if await model.email(email, password: password, register: true) {
                UIDtp = model.identifier
                openOTP = true
            } else {
                alertTitle = "Signup.failure"
                alertMessage = model.message
                showAlert = true
            }
        }
    }
}
#Preview {
    SignupView(
        user:SessionViewModel.previewData, formWidth: .constant(350), newUser: .constant(false)
    )
}

// MARK: OTP新規登録
struct OTPSignupView: View {
    @ObservedObject var user: SessionViewModel
    @Binding var UIDtp:String?
    @State private var model = OTPViewModel()
    @State var typeCode = ""
    @State var showAlert = false
    @State var alertMessage:LocalizedStringKey = ""

    

    @State var otpFin = false
    
    var body: some View {
        VStack() {
            Spacer()
                .frame(height:50)
            LogoView()
            Text("signup.otp.title")
                .font(.title)
                .bold()
            
            Text(String(localized:"signup.otp.description"))
                .foregroundColor(.gray)
            if let qrImg = model.image {
                Image(uiImage: qrImg)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 150, height: 150)
                    .padding(.bottom,20)
                    .accessibilityIgnoresInvertColors(true)
                    .accessibilityLabel(LocalizedStringKey("accessibility.qr"))
                Button(action: {
                    UIPasteboard.general.string = model.secret
                }) {
                    HStack(spacing:5) {
                        
                        Symbol(systemName: "clipboard")
                        Text("signup.otp.copyCode")
                    }
                }
                if let otpURL = model.url {
                    Link(destination: otpURL, label: {
                        HStack(spacing:5) {
                            Text("signup.otp.openApp")
                            Symbol(systemName: "arrow.up.forward.app.fill")
                        }.padding(.vertical,10)
                    })
                }
                Divider()
                    .padding(.bottom,10)
                HStack(spacing:15) {
                    TextField("signup.otp.code_check",text:$typeCode)
                        .keyboardDone()
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .frame(width:150)
                    Button(action: {
                        closeKeyboard()
                        doneSetup()
                    }) {
                        Text(String(localized:"done"))
                            .bold()
                            .padding(.horizontal,10)
                            .frame(minWidth:100)
                    }.buttonStyle(.borderedProminent)
                }
                Button(action: {
                    if let pasteText = UIPasteboard.general.string {
                        typeCode = pasteText
                    }
                }) {
                    HStack(spacing:5) {
                        Symbol(systemName: "clipboard.fill")
                        Text(String(localized:"signup.otp.paste"))
                    }
                    .foregroundStyle(Color.orange)
                }
            } else {
                ProgressView(String(localized:"signup.otp.progress"))
            }
            Spacer()
        }.ignoresSafeArea(.keyboard)
        .navigationBarBackButtonHidden()
        .alert(String(localized:"Error"), isPresented: $showAlert) {
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            model.enroll(UIDtp ?? "")
        }
        .padding()
        
        .navigationDestination(isPresented: $otpFin) {
            SignupFinView()
        }
    }
    
    func doneSetup() {
        if model.matches(typeCode, identifier: UIDtp ?? "") {
            otpFin = true
            user.userIdentifier = nil
            do {
                try user.signOut()
            } catch let signOutError as NSError {
                print("サインアウトに失敗しました:", signOutError)
            }
        } else {
            alertMessage = "login.otp.missCode"
            showAlert = true
        }
    }
    
}
// MARK: 新規登録完了
struct SignupFinView: View {
    @EnvironmentObject var nav: NavigationManager
    
    var body: some View {
        VStack() {
            Spacer()
                .frame(height:50)
            LogoView()
            Text("signup.fin.title")
                .font(.title)
                .bold()
            
            Text(String(localized:"signup.fin.description"))
                .foregroundColor(.gray)
            Button(action: {
                nav.resetToRoot()
            }) {
                Text(String(localized:"done"))
                    .bold()
                    .padding(.horizontal,10)
                    .frame(minWidth:100)
            }.buttonStyle(.borderedProminent)
            Spacer()
        }.padding(.horizontal,50)
    }
}

//チェックボックス
public struct CheckBoxStyle: ToggleStyle {
    public func makeBody(configuration: Configuration) -> some View {
        HStack {
            Button {
                configuration.isOn.toggle()
            } label: {
                Image(systemName: configuration.isOn ? "checkmark.app.fill" : "app")
                    .contentTransition(.symbolEffect(.replace))
            }
            .font(.system(size:25))
            .foregroundStyle(configuration.isOn ? Color.accentColor : Color.primary)
        }
    }
}

extension ToggleStyle where Self == CheckBoxStyle {
    public static var checkBox: CheckBoxStyle {
        .init()
    }
}
