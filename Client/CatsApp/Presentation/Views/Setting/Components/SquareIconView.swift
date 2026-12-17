import SwiftUI

struct SquareIconView: View {
    @State var systemName: String
    @State var color:Color
    @State var size:CGFloat?
    var body: some View {
        ZStack {
            Image(systemName: "app.fill")
                .font(.largeTitle)
                .foregroundStyle(color)
                .accessibilityHidden(true)
            Image(systemName: systemName)
                .foregroundStyle(.white)
                .size(size)
                .bold()
        }
    }
}

extension View {
    @ViewBuilder
    func size(_ size:CGFloat?) -> some View {
        if let size {
            self.font(.system(size:size))
        } else {
            self
        }
    }
}

#Preview {
    SquareIconView(systemName: "ladybug.fill",color: Color.red)
}
