import SwiftUI

//iOS26以降のみ図形にガラスエフェクトを付ける
extension View {
    @ViewBuilder
    func glassEffect(_ available:Bool, color: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            if available {
                if color != nil {
                    self.glassEffect(.regular.tint(color).interactive())
                } else {
                    self.glassEffect()
                }
            } else {
                self
            }
        } else {
            self
        }
    }
}
extension ToolbarContent {
    @ToolbarContentBuilder
    func hideSharedBackground(_ hidden: Bool) -> some ToolbarContent {
        if #available(iOS 26.0, *) {
            if hidden {
                self.sharedBackgroundVisibility(.hidden)
            } else {
                self
            }
        } else {
            self
        }
    }
}

extension Shape {
    @ViewBuilder
    func glassEffect(_ color: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            self
                if let color = color {
                    self
                        .fill(color)
                        .glassEffect(true)
                } else {
                    self.glassEffect(true)
                }
        } else {
            if let color = color {
                self.fill(color)
            } else {
                self
            }
        }
    }
}
extension Button {
    @ViewBuilder
    func glassEffectProminent(_ color: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            self
                .glassEffect()
                .buttonStyle(.glassProminent)
        } else {
            if let color = color {
                self
                    .background(color)
            } else {
                self
            }
        }
    }
}

//背景色を切り替える
extension View {
    @ViewBuilder
    func tintToggle(_ toggle:Bool, on: Color, off: Color) -> some View {
        if #available(iOS 26.0, *) {
            if toggle {
                self.tint(on)
            } else {
                self.tint(off)
            }
        } else {
            self
        }
    }
}

    
//navigationSubTitle
extension View {
    @ViewBuilder
    func navigationTitle(_ title:LocalizedStringKey, _ subtitle:LocalizedStringKey) -> some View {
        if #available(iOS 26.0, *) {
            self
                .navigationTitle(title)
                .navigationSubtitle(subtitle)
        } else {
            self.toolbar {
                ToolbarItem(placement: .principal) {
                    VStack {
                        Text(title).font(.headline)
                        Text(subtitle).font(.subheadline)
                    }
                }
            }
        }
    }
}
