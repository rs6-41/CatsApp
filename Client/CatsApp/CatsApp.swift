import SwiftUI
import Combine
import FirebaseCore
import FirebaseAuth
import Firebase
import Observation
import GoogleMobileAds
import FirebaseMessaging
import UserNotifications
import FirebaseAppCheck


// ホスト型の単体テストでは外部通信と通知許可ダイアログを起動しない。
private let runningUnitTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

class AppDelegate: NSObject, UIApplicationDelegate, AdLoaderDelegate, MessagingDelegate, UNUserNotificationCenterDelegate {
    
    @Environment(\.openURL) var openURL
    
    //FCM初期設定
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .badge, .sound])
    }
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        if runningUnitTests { return true }
        //Firebaseのデバッグ設定
        #if DEVKIT
        AppCheck.setAppCheckProviderFactory(AppCheckDebugProviderFactory())
        #else
        AppCheck.setAppCheckProviderFactory(DeviceCheckProviderFactory())
        #endif

        FirebaseApp.configure()
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            print("FCM:通知許可：\(granted)")
        }
        application.registerForRemoteNotifications()
        Messaging.messaging().delegate = self
        return true
    }
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        UserDefaults.standard.set(fcmToken, forKey: "fcmToken")
        NotificationCenter.default.post(name: .fcmTokenReceived, object: nil, userInfo: ["token": fcmToken ?? ""])
    }
    //Firebase初期設定
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if Auth.auth().canHandle(url) {
            print("FirebaseAuth:リダイレクト成功")
            return true
        }
        print("FirebaseAuth:URLハンドルに失敗しました：", url)
        return false
    }
    
    //AdMob初期設定
    var adLoader: AdLoader?
    func adLoader(
        _ adLoader: AdLoader,
        didFailToReceiveAdWithError error: (any Error)
    ) {
        print("AdMob:広告読み込みエラー \(String(describing: error))")
    }

    func adLoaderDidFinishLoading(_ adLoader: AdLoader) {
        print("AdMob: 広告読み込み成功")
    }

    // 通知を開いた際に反応
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        // postID を取得して表示
        if let postID = userInfo["postID"] as? String {
            openURL(URL(string:"catsapp://post?id=\(postID)")!)
        }

        completionHandler()
    }
}

extension Notification.Name {
    static let fcmTokenReceived = Notification.Name("fcmTokenReceived")
}


let appGroup = UserDefaults(suiteName: "group.com.catsapp")!

@main
struct CatsAppApp: App {
    @StateObject var user = SessionViewModel()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @State var languageState = LanguageState()
    
    @AppStorage("server") var server: String = "https://cat.rs6apps.com/API"
    
    //サインイン設定
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @State var loginModal:Bool = false
    @AppStorage("ssohash") var ssohash: String = ""
    @AppStorage("fcmToken") var fcmToken = ""
    
    @State var openTab = "top"
    @State var openPost = false
    @State var openPostID = ""
    
    @State var ban = false
    
    //起動時のサーバー通知
    @State private var showAlert = false
    @State private var alertTitle:LocalizedStringKey = ""
    @State private var alertMessage:String = ""
    @AppStorage("watchedMessage") var watchedMessage = ""
    
    //デバッグ設定
    @AppStorage("devmode") var DevMode = 0
    @AppStorage("backendType") var backendType = ""
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    
    //機能フラグ
    @AppStorage("flag_open_checkserver") var flag_open_checkserver = true
    
    @Environment(\.openURL) var openURL
    
    var body: some Scene {
        @Bindable var bindableState = languageState
        WindowGroup {
            if runningUnitTests {
                EmptyView()
            } else {
                ZStack {
                    ContentView(user: user, loginModal: $loginModal, openTab: $openTab,openPost:$openPost,openPostID:$openPostID)
                        .onAppear() {
                            if ssohash != "" {
                                user.userIdentifier = ssohash
                            }
                            debugMode()
                            user.server = server
                            check()
                            offlineDebugData()
                            MobileAds.shared.start()
                        }
                        .environmentObject(user)
                        .environment(languageState)
                        .environment(\.locale, languageState.type.locale)
                    //BANチェック
                        .onChange(of:user.userInfo.hidden) {
                            if user.userInfo.hidden ?? false {
                               ban = true
                            }
                        }
                        .alert(LocalizedStringKey("account.ban"), isPresented: $ban){
                            Button("account.ban.logout",role: .destructive){
                                if let url = URL(string: "catsapp://signout") {
                                    openURL(url)
                                }
                            }
                            Button("account.ban.contact",role: .cancel){
                                let email = "catapps@rs6apps.com"
                                let subject = "Appeal against account ban"
                                let body = "Account ID:\(user.userInfo.id)"
                                let urlString = "mailto:\(email)?subject=\(subject)&body=\(body)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                                if let url = URL(string: urlString) {
                                    openURL(url)
                                    Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { _ in
                                        exit(0)
                                    }
                                }
                            }
                        } message: {
                            Text("account.ban.description")
                        }
                
                    //デバイストークンの管理
                        .onChange(of:[user.userInfo.ssohash,fcmToken]) {
                            Task {
                                let updated = await user.registerToken(fcmToken)
                                if updated {
                                    print("デバイストークン更新")
                                }
                            }
                        }
                    //共有アラート
                        .alert(alertTitle, isPresented: $showAlert) {
                            Button(LocalizedStringKey("ok")) {
                            }
                        } message: {
                            Text(LocalizedStringKey(alertMessage))
                        }
                    //状態同期
                        .onChange(of: user.server) {
                            server = user.server
                        }
                        .onChange(of: offlineDebugMode) {
                            offlineDebugData()
                        }
                    //URLスキーム
                        .onOpenURL { url in
                            // 投稿表示 | catsapp://post?id=XXX
                            // ログアウト       | catsapp://signout
                            // オフラインデバッグ | catsapp://offline
                            // 開発モード        | catsapp://dev?
                            // mode = 0:None, 1:DevKit, 2:Beta, 3:CBT
                            // server = サーバーURL
                            switch url.host {
                            case "post":
                                let components = URLComponents(
                                    url: url,
                                    resolvingAgainstBaseURL: false
                                )
                                if let queryItems = components?.queryItems,
                                   let postid = queryItems.first(
                                    where: { $0.name == "id"
                                    })?.value {
                                    openTab = "top"
                                    openPostID = postid
                                    openPost = true
                                }
                            case "signout":
                                openTab = "top"
                                signout()
                                loginModal = true
                            case "offline":
                                if DevMode != 0 {
                                    offlineDebugMode = true
                                }
                            case "dev":
                                #if !RELEASE
                                let components = URLComponents(
                                    url: url,
                                    resolvingAgainstBaseURL: false
                                )
                                if let queryItems = components?.queryItems,
                                   let modeString = queryItems.first(
                                    where: { $0.name == "mode"
                                    })?.value,
                                let mode = Int(modeString) {
                                    DevMode = mode
                                }
                                #endif
                            default:
                                print("Opened url scheme")
                            }
                        }
                
                
                
                }
            }
        }
    }
    //デバッグモードの設定
    func debugMode() {
        #if DEVKIT
            DevMode = 1
        #elseif CBT
            DevMode = 3
        #elseif BETA
            DevMode = 2
        #elseif GM
            DevMode = 0
        #elseif RELEASE
            DevMode = 0
        #else
            DevMode = 0
        #endif
    }
    //起動時の通知
    func check() {
        if flag_open_checkserver {
            Task {
                let check = await user.serverStatus(server)
                if !check.0 || !check.1 {
                    alertTitle = LocalizedStringKey("serverError.title.notConnect")
                    alertMessage = "serverError.description.notConnect"
                    showAlert = true
                } else {
                    if let message = check.2 {
                        let lang = Bundle.main.preferredLocalizations.first ?? "en"
                        alertTitle = "serverError.title.message"
                        switch lang {
                        case "ja":
                            alertMessage = message.ja ?? ""
                        case "en":
                            alertMessage = message.en ?? ""
                        case "zh-Hans":
                            alertMessage = message.cs ?? ""
                        case "zh-Hant":
                            alertMessage = message.ct ?? ""
                        default:
                            alertMessage = message.en ?? ""
                        }
                        if message.uuid != "" && watchedMessage != message.uuid {
                            showAlert = true
                            watchedMessage = message.uuid ?? ""
                        }
                    }
                }
            }
        }
    }
    //デバッグ設定
    func offlineDebugData() {
        if offlineDebugMode {
            user.userIdentifier = "test"
            user.userInfo = SessionViewModel.previewData.userInfo
            user.posts = SessionViewModel.previewData.posts
            signinType = "debug"
            signinStatus = true
        }
    }
    //サインアウト
    func signout() {
        do {
            try user.signOut()
        } catch let signOutError as NSError {
            alertTitle =  LocalizedStringKey("Error")
            alertMessage = "signout.error:\(signOutError)"
            showAlert = true
        }
        user.userIdentifier = nil
        user.userInfo = NullUser
        signinType = ""
        signinStatus = false
        offlineDebugMode = false
    }
    
}

