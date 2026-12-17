import SwiftUI

extension View {
    @ViewBuilder
    
    // MARK: キーボードの完了ボタン
    func keyboardDone(hidden:Bool? = false) -> some View {
        self.toolbar {
            if !(hidden ?? false) {
                ToolbarItem(placement: .keyboard, content: {
                    HStack {
                        Spacer()
                        Button(action: {
                            closeKeyboard()
                        }, label: {
                            Text(LocalizedStringKey("done"))
                        }).bold()
                            .buttonStyle(.bordered)
                    }
                })
            }
        }
    }
    
    
    // MARK: 生成AIの呼び出し
    func genAIButton() -> some View {
        self.toolbar {
            ToolbarItem(placement: .keyboard, content: {
                HStack {
                    Spacer()
                    Button(action: {
                    }, label: {
                        Text(LocalizedStringKey("ai.button"))
                    }).bold()
                    Spacer()
                    Button(action: {
                        closeKeyboard()
                    }, label: {
                        Text(LocalizedStringKey("done"))
                    }).bold()
                        .buttonStyle(.bordered)
                           
                }
            })
        }
    }
}

