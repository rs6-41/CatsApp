import SwiftUI
import Translation
import Foundation

@available(iOS 18.0, *)
struct TranslationText: View {
    @State var text:String
    @State var translate = false
    @State var translatedText = ""
    @State var error = false
    @State private var translationConfiguration: TranslationSession.Configuration?
    @State var languageCode:String
    @State var errorCode = ""
    @State var userLang = NSLocale.current.language.languageCode!.identifier
    @AppStorage("DevMode") var DevMode = 0
    var body: some View {
        VStack(alignment: .leading) {
            Text(translatedText == "" ? text:translatedText)
                .onAppear() {
                    self.translationConfiguration = .init(
                        source: .init(identifier: languageCode),
                        target: .init(identifier: userLang)
                    )
                }
                .translationTask(translationConfiguration) { session in
                    do {
                        translatedText = try await session
                            .translate(text).targetText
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
        }.onAppear() {
            self.translationConfiguration = .init(
                source: .init(identifier: languageCode),
                target: .init(identifier: userLang)
            )
        }
    }

}

#Preview {
    if #available(iOS 18.0, *) {
        TranslationView(text: "", languageCode: "ja")
    }
}


enum TranslationDownloadError: Error {
    case failed(language: String, underlying: Error)
}

