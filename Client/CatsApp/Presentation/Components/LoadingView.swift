import SwiftUI

struct LoadingView: View {
    var body: some View {
        Color.black.opacity(0.4)
            .edgesIgnoringSafeArea(.all)
        ProgressView()
            .progressViewStyle(
                CircularProgressViewStyle(tint: .white)
            )
            .scaleEffect(2)
            .accessibilityLabel(LocalizedStringKey("accessibility.loading"))
    }
}

#Preview {
    LoadingView()
}
