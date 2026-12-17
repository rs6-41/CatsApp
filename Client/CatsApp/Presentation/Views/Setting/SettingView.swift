import SwiftUI
import GoogleSignIn
import Firebase
import FirebaseAuth
import LicenseList

struct SettingView: View {
    @ObservedObject var user: SessionViewModel
    @Binding var loginModal:Bool
    @State private var isLoading = false
    @Environment(LanguageState.self) var languageState
    
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @AppStorage("genModel") var genModel = ""
   @Binding var newUser:Bool
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @AppStorage("translation") var translation = true
    @AppStorage("autoTranslation") var autoTranslation = false
    @State var debugMenu = false
    @State private var selectedLanguage: String = ""
    @AppStorage("hideAI") var hideAI = false
    @State var accountDeleteModal = false
    
    @AppStorage("devmode") var DevMode = 0
        // 0:None
        // 1:DevKit
        // 2:Beta
        // 3:CBT
    
    @AppStorage("puns") var puns = false
    
    
    //機能フラグ
    @AppStorage("flag_translation") var flag_translation = true
    @AppStorage("flag_translation_auto") var flag_translation_auto = true
    @AppStorage("flag_account_signout") var flag_account_signout = true
    @AppStorage("flag_genai") var flag_genai = false
    @AppStorage("flag_genai_gpt") var flag_genai_gpt = false
    @AppStorage("flag_genai_apple") var flag_genai_apple = false
    @AppStorage("flag_genai_deepseek") var flag_genai_deepseek = false
    @AppStorage("flag_account_delete") var flag_account_delete = true
    
    var body: some View {
        @Bindable var bindableState = languageState
        ZStack {
            NavigationStack {
                Form {
                    if (signinStatus && user.userInfo.id != "") {
                        Section() {
                            NavigationLink(
                                destination: ProfilePageView(user: user,userInfo: $user.userInfo,previewImage:$previewImage,previewImageToggle:$previewImageToggle, puns: $puns)
                            ) {
                                IconView(userInfo: $user.userInfo, user: user)
                            }.frame(maxWidth: .infinity)
                                .alignmentGuide(.listRowSeparatorLeading) { _ in
                                        .zero
                                }
                            if user.userInfo.verification == false {
                                Button(action: {
                                    
                                }) {
                                    Text("profile.get_verified")
                                }
                            }
                        }
                    }
                    if signinStatus {
                        Section(
                            header: Text(
                                LocalizedStringKey("setting.account.title")
                            )
                        ) {
                            HStack(spacing:5) {
                                SquareIconView(systemName: "person.crop.circle", color: Color.gray)
                                Text(LocalizedStringKey("setting.account.ssotype.title"))
                                Spacer()
                                SSOListContentView(serviceName: signinType)
                            }
                        }
                    }
                    Section(
                        header: Text(
                            LocalizedStringKey("setting.display.title")
                        )
                    ) {
                        HStack(spacing:3) {
                            SquareIconView(systemName: "globe", color: Color.blue)
                            Picker(LocalizedStringKey("setting.langage"), selection: $bindableState.type) {
                                Text(LocalizedStringKey("setting.langage.system")).tag(LanguageType.system)
                                Text("日本語").tag(LanguageType.ja)
                                Text("English").tag(LanguageType.en)
                                Text("简体中文").tag(LanguageType.chs)
                                Text("繁體中文").tag(LanguageType.cht)
                            }
                        }
                        /*
                        Picker(
                            LocalizedStringKey("setting.appearance"),
                            selection: $appearanceMode
                        ) {
                            Text(
                                LocalizedStringKey("setting.appearance.system")
                            )
                            .tag(0)
                            Text(LocalizedStringKey("setting.appearance.light"))
                                .tag(1)
                            Text(LocalizedStringKey("setting.appearance.dark"))
                                .tag(2)
                        }*/
                        HStack(spacing:3) {
                            SquareIconView(systemName: "nosign", color: Color.red)
                            Toggle(LocalizedStringKey("setting.post.hide.ai"), isOn: $hideAI)
                        }
                        if flag_translation {
                            HStack(spacing:3) {
                                SquareIconView(systemName: "translate", color: Color.teal,size:14)
                                Toggle(LocalizedStringKey("setting.translation"), isOn: $translation)
                            }
                            if flag_translation_auto {
                                if translation {
                                    HStack(spacing:3) {
                                        SquareIconView(systemName: "arrow.trianglehead.2.clockwise.rotate.90", color: Color.orange)
                                        Toggle(LocalizedStringKey("setting.translation.auto"), isOn: $autoTranslation)
                                    }
                                }
                            }
                        }
                        
                        if flag_genai {
                            HStack(spacing:3) {
                                SquareIconView(systemName: "brain.head.profile", color: Color.blue)
                                Picker(
                                    LocalizedStringKey("setting.aimodel.title"),
                                    selection: $genModel
                                ) {
                                    Text(LocalizedStringKey("setting.aimodel.chatgpt")).tag("chatgpt")
                                    Text(LocalizedStringKey("setting.aimodel.apple")).tag("apple")
                                    Text(LocalizedStringKey("setting.langage.deepseek")).tag("deepseek")
                                }
                            }
                        }
                    }
                    Section() {
                        if flag_account_signout {
                            if user.userIdentifier != nil {
                                Button(action: {
                                    signout()
                                }) {
                                    Text(LocalizedStringKey("setting.logout"))
                                        .foregroundStyle(.red)
                                }
                            } else {
                                Button(action: {
                                    isLoading = true
                                    loginModal.toggle()
                                }) {
                                    Text(LocalizedStringKey("setting.login"))
                                }
                            }
                        }
                    }.contentMargins(.top, 0)
                    
                    if user.userIdentifier != nil {
                        Section(
                            header: Text(
                                LocalizedStringKey("setting.account.title")
                            )
                        ) {
                            if flag_account_delete {
                                Button(action: {
                                    accountDeleteModal = true
                                }) {
                                    Text(LocalizedStringKey("account.delete.title"))
                                        .foregroundStyle(.red)
                                }
                            }
                        }
                    }
                    
                    Section(
                        header: Text(
                            LocalizedStringKey("setting.info.title")
                        )
                    ) {
                        let currentAppVersionString = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
                        HStack(spacing:5) {
                            SquareIconView(systemName: "info", color: Color.gray)
                            Text(LocalizedStringKey("setting.info.version"))
                            Spacer()
                            HStack(spacing:2) {
                                switch DevMode {
                                case 0:
                                    Text("Rel")
                                case 1:
                                    Text("DevKit")
                                case 2:
                                    Text("Beta")
                                case 3:
                                    Text("CBT")
                                default:
                                    EmptyView()
                                }
                                Text(currentAppVersionString ?? "unknown")
                            }.foregroundStyle(.gray)
                        }.accessibilityElement(children: .combine)
                        NavigationLink(destination: {
                            LicenseView()
                        }, label: {
                            HStack {
                                SquareIconView(systemName: "building.columns.fill", color: Color.gray)
                                Text(LocalizedStringKey("setting.license"))
                            }
                        })
                        TermsView(text:"terms.link")
                        TermsView(text:"privacy.link")
                    }
                    
                    if DevMode == 1 {
                        Section() {
                            HStack(spacing:3) {
                                SquareIconView(systemName: "filemenu.and.selection", color: Color.gray,size:14)
                                Toggle(LocalizedStringKey("setting.debug.display"), isOn: $debugMenu)
                            }
                        }
                    }
                    if DevMode != 0 && debugMenu {
                        DebugSettingView(user: user, loginModal: $loginModal, offlineDebugMode: $offlineDebugMode, signinType: $signinType, signinStatus: $signinStatus, newUser: $newUser, genModel: $genModel, DevMode: $DevMode)
                    }
                    
                }
                .sheet(isPresented: $accountDeleteModal) {
                    DeleteUserView(user: user)
                }
                .navigationTitle(Text(LocalizedStringKey("setting.title")))
                
                    .toolbar {
                        ToolbarItem(placement: .principal) {
                            if offlineDebugMode {
                                HStack {
                                    Symbol(awesome:"e490")
                                    Text("debug.offline.on")
                                }
                                .foregroundStyle(.red)
                            }
                        }
                    }
            }.navigationViewStyle(.stack)
                .onAppear() {
                    reloadUser()
                }
            .refreshable {
                reloadUser()
            }
            .onChange(of:user.userInfo.id) {
                isLoading = false
            }
            if isLoading {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
            }
        }
    }
    func reloadUser() {
        Task {
            let getUserInfo = await user.loadAccount(signinStatus: signinStatus,
                offlineDebugMode: offlineDebugMode
            )
            if let userInfo = getUserInfo.0 {
                user.userInfo = userInfo
            }
            isLoading = false
        }
    }
    func signout() {
        isLoading = true
        do {
            try user.signOut()
        } catch let signOutError as NSError {
            print("サインアウトに失敗しました:", signOutError)
        }
        user.userIdentifier = nil
        isLoading = false
        user.userInfo = NullUser
        signinType = ""
        signinStatus = false
        offlineDebugMode = false
        isLoading = false
    }
}

#Preview {
    SettingView(user:SessionViewModel.previewData, loginModal: .constant(false),newUser:.constant(false),previewImage:.constant(""),previewImageToggle:.constant(false))
}
