import SwiftUI

//英語を改行させない
struct CharWrappingLabel: UIViewRepresentable {
    let text: String
    var font: UIFont = .systemFont(ofSize: 16)
    var textColor: UIColor = .label
    var alignment: NSTextAlignment = .natural

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.numberOfLines = 0
        label.lineBreakMode = .byCharWrapping
        label.textAlignment = alignment
        label.font = font
        label.textColor = textColor
        label.adjustsFontForContentSizeCategory = true
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }

    func updateUIView(_ uiView: UILabel, context: Context) {
        uiView.text = text
        DispatchQueue.main.async {
            if let superview = uiView.superview {
                uiView.preferredMaxLayoutWidth = superview.bounds.width - 20
            }
        }
    }
}
