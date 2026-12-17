//
//  ListMenuView.swift
//  CatsApp
//

import SwiftUI



struct ListMenuButton: View {
    var icon: String
    var sfsymbol = false
    var text: LocalizedStringKey
    @Binding var flag: Bool
    var color: Color

    var body: some View {
        let fg = flag ? Color(UIColor.secondarySystemBackground) : Color(UIColor.secondarySystemBackground)
        let bg = flag ? color : Color(UIColor.tertiarySystemFill)

        Button(action: { flag.toggle() }) {
            HStack(spacing: 3) {
                Symbol(systemName:sfsymbol ? nil:icon, awesome: sfsymbol ? icon:nil, frame: 25)
                    .accessibilityHidden(true)
                Text(text)
            }
            .foregroundStyle(fg)
            .padding(.vertical, 6)
            .padding(.horizontal, 12.5)
        }
        .background(bg, in: Capsule())
    }
}
