import SwiftUI
import Translation
import NaturalLanguage

@available(iOS 18.0, *)
struct TranslationView: View {
    @State var text:String
    @State var translate = false
    @State var translatedText = ""
    @State var error = false
    @State private var translationConfiguration: TranslationSession.Configuration?
    @State var languageCode:String
    @State var errorCode = ""
    @State var userLang = NSLocale.current.language.languageCode!.identifier
    @AppStorage("autoTranslation") var autoTranslation = false
    @AppStorage("translation") var translation = true
    @AppStorage("flag_translation") var flag_translation = true
    @AppStorage("DevMode") var DevMode = 0
    var body: some View {
        if flag_translation && translation {
            VStack(alignment: .leading) {
                Button(action: {
                    translate.toggle()
                }) {
                    Text(translate ? "post.translate.button.hide":"post.translate.button")
                        .foregroundStyle(.blue)
                        .fontWeight(.semibold)
                }
                if translate {
                    Text(translatedText)
                        .onAppear() {
                            let recognizer = NLLanguageRecognizer()
                            recognizer.processString(text)
                            let languageCode = recognizer.dominantLanguage?.rawValue ?? userLang
                            self.translationConfiguration = .init(source: .init(identifier: languageCode),target: .init(identifier: userLang))
                        }
                        .translationTask(translationConfiguration) { session in
                            do {
                                translatedText = try await session.translate(text).targetText
                            } catch {
                                self.error = true
                                print(error)
                                errorCode = "\(error)"
                            }
                        }
                    if error {
                        Text("post.translate.error")
                            .foregroundStyle(.gray)
                        if DevMode == 1 {
                            Text(errorCode)
                        }
                    }
                }
            }.onAppear() {
                if autoTranslation {
                    translate = true
                }
            }
            .onChange(of:autoTranslation) {
                if autoTranslation {
                    translate = true
                }
            }
        }
    }

}

#Preview {
    if #available(iOS 18.0, *) {
        TranslationView(text: "", languageCode: "ja")
    }
}
