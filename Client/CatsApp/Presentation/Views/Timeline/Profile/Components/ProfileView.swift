import SwiftUI
import NaturalLanguage

struct ProfileView: View {
    @Binding var userInfo:User
    @State var iconSize:CGFloat = 70
    @State var edit:Bool
    @State var textWidth:CGFloat = 0
    @ObservedObject var user: SessionViewModel
    @State var languageCode = ""
    @State var userLang = NSLocale.current.language.languageCode!.identifier
    
    
    var body: some View {
        VStack {
            if userInfo.icon != nil {
                IconView(userInfo: $userInfo, user: user)
                    .padding(.horizontal,5)
            }
            if userInfo.profile != nil {
                ZStack {
                    GeometryReader { geo in
                        Spacer()
                            .onAppear() {
                                textWidth = geo.size.width
                            }
                            .onChange(of:geo.size.width) {
                                textWidth = geo.size.width
                            }
                    }
                    .frame(maxHeight:0)
                    VStack(alignment: .leading, spacing: 0) {
                        CharWrappingLabel(text: userInfo.profile ?? "")
                            .frame(width: textWidth, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .lineLimit(4)
                            .onAppear() {
                                let recognizer = NLLanguageRecognizer()
                                recognizer.processString(userInfo.profile ?? "")
                                languageCode = recognizer.dominantLanguage?.rawValue ?? userLang
                            }
                        if #available(iOS 18.0, *) {
                            if languageCode != userLang && languageCode != "" {
                                TranslationView(text:userInfo.profile ?? "", languageCode: languageCode)
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal,10)
    }
}

#Preview {
    VStack {
        ProfileView(userInfo: .constant(SessionViewModel.previewData.userInfo), edit: true, user: SessionViewModel.previewData)
            .environment(\.locale, .init(identifier: preview_lang))
    }
}
