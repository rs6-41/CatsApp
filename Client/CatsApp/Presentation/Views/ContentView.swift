import SwiftUI
import SystemConfiguration

struct ContentView: View {
    @ObservedObject var user: SessionViewModel
    @State var edit = true
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @State var newUser = false
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @AppStorage("ssohash") var ssohash = ""
    @Binding var loginModal:Bool
    @State var previewImage:String = ""
    @State var previewImageToggle:Bool = false
    
    @Binding var openTab:String
    @Binding var openPost:Bool
    @Binding var openPostID:String
    
    //機能フラグ
    @AppStorage("flag_tab_post") var flag_tab_post = true
    @AppStorage("flag_tab_notification") var flag_tab_notification = true
    @AppStorage("flag_tab_loop") var flag_tab_loop = true
    @AppStorage("flag_account_new_profile") var flag_account_new_profile = true
    @AppStorage("flag_account_signin") var flag_account_signin = true
    @AppStorage("flag_tab_search") var flag_tab_search = true
    
    var body: some View {
        ZStack {
            TabView(selection: $openTab) {
                if flag_tab_post {
                    TopView(user: user,newUser:$newUser,previewImage:$previewImage,previewImageToggle:$previewImageToggle,openPost:$openPost,openPostID:$openPostID)
                        .tabItem {
                            Symbol(systemName: "house")
                            Text(LocalizedStringKey("home"))
                        }
                        .tag("top")
                        .keyboardShortcut("h", modifiers: [.command])
                }
                if flag_tab_notification {
                    NotificationView(user: user, previewImage:$previewImage,previewImageToggle:$previewImageToggle)
                        .tabItem {
                            Symbol(systemName: "bell.badge")
                            Text(LocalizedStringKey("notification"))
                        }
                        .tag("notification")
                        .keyboardShortcut("n", modifiers: [.command])
                }
            if flag_tab_search {
                SearchView(user: user,previewImage:$previewImage,previewImageToggle:$previewImageToggle)
                    .tabItem {
                        Symbol(systemName: "magnifyingglass")
                        Text(LocalizedStringKey("search"))
                    }
                    .tag("search")
                    .keyboardShortcut("f", modifiers: [.command])
            }
                
                SettingView(user: user, loginModal: $loginModal,newUser:$newUser,previewImage:$previewImage,previewImageToggle:$previewImageToggle)
                    .tabItem {
                        Symbol(systemName: "gearshape")
                        Text(LocalizedStringKey("setting"))
                    }
                    .tag("setting")
                    .keyboardShortcut(",", modifiers: [.command])
            }
        }
        .fullScreenCover(isPresented: $newUser, content: {
            if flag_account_new_profile {
                ProfileEditPageView(newUser: true, user: user, userInfo: $user.userInfo)
            } else {
                    Spacer()
                        .onAppear() {
                            newUser = false
                        }
            }
        })
        .sheet(isPresented: $loginModal) {
            if flag_account_signin {
                LoginView(user: user, newUser: $newUser,relogin:false, relogined: .constant(false))
                    .interactiveDismissDisabled()
            } else {
                Spacer()
                    .onAppear {
                        loginModal = false
                    }
            }
        }
        .onAppear {
            user.userIdentifier = ssohash
            if user.userIdentifier ?? "" == "" {
                loginModal = true
            } else {
                getUser()
            }
            
        }
        .onChange(of: signinStatus) {
            if signinStatus {
                getUser()
            }
        }
        .onChange(of:user.userIdentifier) {
            if user.userIdentifier ?? "" == "" {
                loginModal = true
            }
        }
        .onChange(of: loginModal) {
            if loginModal == false && (user.userIdentifier == nil || user.userIdentifier == "") , signinStatus {
                getUser()
            }
        }
    }
    func getUser() {
        //ログインユーザーの情報取得
        guard signinStatus else {
            return
        }

        Task {
            let getUserInfo = await user.loadAccount(signinStatus: signinStatus,
                offlineDebugMode: offlineDebugMode
            )
            if let info = getUserInfo.0 {
                user.userInfo = info
            }
            if getUserInfo.1 {
                newUser = true
            }
        }
    }
}

#Preview {
    ContentView(user: SessionViewModel.previewData, loginModal: .constant(false), openTab: .constant("top"), openPost: .constant(false),openPostID: .constant(""))
}
