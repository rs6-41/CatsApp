//
//  TermsView.swift
//  CatsApp
//
//  Created by 颯毅 on 2025/12/24.
//

import SwiftUI

struct TermsView: View {
    let text:LocalizedStringKey
    @State var isShowtTerms = false
    @State var isShowtPrivacy = false
    var body: some View {
        Text(text)
            .environment(\.openURL, OpenURLAction { url in
                let link = url.description
                switch link {
                case "#terms":isShowtTerms.toggle()
                case "#privacy":isShowtPrivacy.toggle()
                default:break
                }
                return .handled
            })
            .sheet(isPresented: $isShowtTerms) {
                SFSafariView(url: termsURL)
            }
            .sheet(isPresented: $isShowtPrivacy) {
                SFSafariView(url: privacyURL)
            }
    }
}

#Preview {
    TermsView(text: LocalizedStringKey("agree.terms.and.privacy"))
}
