//機能フラグ

import SwiftUI

struct FeatureFlagView: View {
    //タブ
    @AppStorage("flag_tab_post") var flag_tab_post = true
    @AppStorage("flag_tab_notification") var flag_tab_notification = true
    @AppStorage("flag_tab_loop") var flag_tab_loop = true
    @AppStorage("flag_tab_search") var flag_tab_search = true
    
    //起動フロー
    @AppStorage("flag_open_checkserver") var flag_open_checkserver = true
    
    //アカウント情報
    @AppStorage("flag_account_signin") var flag_account_signin = true
    @AppStorage("flag_account_signup") var flag_account_signup = true
    @AppStorage("flag_account_resetPW") var flag_account_resetPW = true
    @AppStorage("flag_account_signout") var flag_account_signout = true
    @AppStorage("flag_account_sso_apple") var flag_account_sso_apple = true
    @AppStorage("flag_account_sso_google") var flag_account_sso_google = true
    @AppStorage("flag_account_new_profile") var flag_account_new_profile = true
    @AppStorage("flag_account_delete") var flag_account_delete = true
    
    //タイムライン
    @AppStorage("flag_saveImage") var flag_saveImage = true
    @AppStorage("flag_haptic_menu") var flag_haptic_menu = true
    @AppStorage("flag_translation") var flag_translation = true
    @AppStorage("flag_translation_auto") var flag_translation_auto = true
    
    @AppStorage("translation") var translation = true
    @AppStorage("autoTranslation") var autoTranslation = false
    
    //生成AI
    @AppStorage("flag_genai") var flag_genai = false
    @AppStorage("flag_genai_gpt") var flag_genai_gpt = true
    @AppStorage("flag_genai_apple") var flag_genai_apple = false
    @AppStorage("flag_genai_deepseek") var flag_genai_deepseek = false
    var body: some View {
        List {
            Section(header:Text("タブ")) {
                Toggle("タイムライン", isOn: $flag_tab_post)
                Toggle("通知", isOn: $flag_tab_notification)
                Toggle("Loop（廃止）", isOn: $flag_tab_loop)
                    .disabled(true)
                Toggle("検索", isOn: $flag_tab_search)
            }
            Section(header:Text("起動フロー")) {
                Toggle("起動時にサーバー確認", isOn: $flag_open_checkserver)
            }
            Section(header:Text("アカウント")) {
                Toggle("ログイン", isOn: $flag_account_signin)
                Toggle("新規登録", isOn: $flag_account_signup)
                Toggle("パスワードリセット", isOn: $flag_account_resetPW)
                Toggle("サインアウト", isOn: $flag_account_signout)
                Toggle("Appleでサインイン", isOn: $flag_account_sso_apple)
                Toggle("Googleでログイン", isOn: $flag_account_sso_google)
                Toggle("新規登録時にプロフィール作成", isOn: $flag_account_new_profile)
                Toggle("アカウント削除", isOn: $flag_account_delete)
            }
            
            Section(header:Text("タイムライン")) {
                Toggle("画像の保存", isOn: $flag_saveImage)
                Toggle("触覚タッチのプレビュー", isOn: $flag_haptic_menu)
                Toggle("翻訳", isOn: $flag_translation)
                    .onChange(of:flag_translation) {
                        translation = flag_translation
                    }
                Toggle("自動的に翻訳する(設定)", isOn: $flag_translation_auto)
                    .onChange(of:flag_translation_auto) {
                        if !flag_translation_auto {
                            autoTranslation = false
                        }
                    }
            }
            Section(header:Text("生成AI")) {
                Toggle("生成AI機能の有効化", isOn: $flag_genai)
                Toggle("ChatGPT", isOn: $flag_genai_gpt)
                Toggle("Apple Inteligence", isOn: $flag_genai_apple)
                Toggle("DeepSeek", isOn: $flag_genai_deepseek)
            }
        }.navigationTitle("機能フラグ")
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    FeatureFlagView()
}
