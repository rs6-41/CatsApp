//デバッグ設定

import SwiftUI
import GoogleSignIn
import Firebase
import FirebaseAuth
import UserNotifications

struct DebugSettingView: View {
    @State private var fcmTokenStatus = false
    @ObservedObject var user: SessionViewModel
    @Binding var loginModal:Bool
    @Binding var offlineDebugMode: Bool
    @Binding var signinType:String
    @Binding var signinStatus:Bool
    @AppStorage("backendType") var backendType = ""
    @Binding var newUser:Bool
    @Binding var genModel:String
    @Binding var DevMode:Int
    @AppStorage("fcmToken") var fcmToken = ""
    //DevMode
    // 0:None
    // 1:DevKit
    // 2:Beta
    // 3:CBT
    
    
    
    var body: some View {
        List {
            //-------------------------
            //情報
            Section(header:Text("DEBUG: ユーザー情報")) {
                if user.userIdentifier == nil {
                } else {
                    HStack {
                        Text("debug.setting.uid")
                        Spacer()
                        Text(
                            "\(String(describing: user.userIdentifier ?? ""))"
                        )
                        .textSelection(.enabled)
                        .lineLimit(1)
                        .foregroundColor(.gray)
                    }
                }
                if fcmToken != "" {
                    HStack {
                        Text("debug.setting.fcmToken")
                        Spacer()
                        Text(fcmToken)
                            .textSelection(.enabled)
                            .lineLimit(1)
                            .foregroundColor(.gray)
                    }
                }
                Button(action: {
                    Task {
                        fcmTokenStatus = await user.registerToken(fcmToken)
                    }
                }) {
                    HStack {
                        if fcmTokenStatus {
                            Image(systemName:"checkmark")
                                .foregroundStyle(.green)
                                .onAppear() {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        fcmTokenStatus = false
                                    }
                                }
                        }
                        Text("デバイストークンの強制同期")
                    }
                }
            }
            
            //-------------------------
            //サーバー選択
            Section(header:Text("DEBUG: サーバー")) {
                HStack {
                    Text("debug.setting.server")
                    Spacer()
                    TextField(
                        LocalizedStringKey(
                            "debug.setting.server.field"
                        ),
                        text: $user.server
                    ).multilineTextAlignment(.trailing)
                        .disabled(DevMode != 1)
                }
                Picker(
                    LocalizedStringKey("debug.setting.server.picker"),
                    selection: $user.server
                ) {
                    Text(LocalizedStringKey("debug.setting.server.none"))
                        .tag("")
                    Text(LocalizedStringKey("debug.setting.server.localhost"))
                        .tag(serverURL.localhost)
                    if DevMode == 1 {
                        Text(
                            LocalizedStringKey(
                                "debug.setting.server.dev.rs6apps.com"
                            )
                        )
                        .tag(serverURL.dev)
                    }
                    Text(
                        String(
                            localized:"debug.setting.server.beta.rs6apps.com"
                        )
                    )
                    .tag(serverURL.beta)
                    Text(
                        LocalizedStringKey("debug.setting.server.cat.rs6apps.com")
                    )
                    .tag(serverURL.rel)
                }.pickerStyle(.segmented)
                if DevMode == 1 {
                    HStack {
                        Text("debug.setting.backend.extension.title")
                        Spacer()
                        TextField(
                            LocalizedStringKey(
                                "debug.setting.backend.extension.field"
                            ),
                            text: $backendType
                        ).multilineTextAlignment(.trailing)
                    }
                }
            }
            //-------------------------
            //デバッグモード
            Section(header:Text("DEBUG: デバッグ機能")) {
                HStack(spacing:3) {
                    Picker(
                        LocalizedStringKey("debug.mode.title"),
                        selection: $DevMode
                    ) {
                        HStack {
                            Text(LocalizedStringKey("Rel"))
                        }.tag(0)
                        HStack {
                            Text(LocalizedStringKey("Dev"))
                        }.tag(1)
                        HStack {
                            Text(LocalizedStringKey("CBT"))
                        }.tag(2)
                        HStack {
                            Text(LocalizedStringKey("Beta"))
                        }.tag(3)
                    }
                }
                NavigationLink {
                    FeatureFlagView()
                } label: {
                    HStack {
                        Text("debug.setting.flag.title")
                        Spacer()
                    }
                }
                Toggle(isOn: $offlineDebugMode, label: {
                    Text(LocalizedStringKey("debug.offline.isOn"))
                })
                .onChange(of:offlineDebugMode) {
                    if !offlineDebugMode {
                        signout()
                    }
                }
            }
        }
    }
    
    //サインアウト
    func signout() {
        do {
            try user.signOut()
        } catch let signOutError as NSError {
            print("サインアウトに失敗しました:", signOutError)
        }
        user.userIdentifier = nil
        user.userInfo = NullUser
        signinType = ""
        signinStatus = false
        offlineDebugMode = false
    }
}
