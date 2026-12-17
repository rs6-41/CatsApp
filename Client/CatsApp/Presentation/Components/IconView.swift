import SwiftUI
import CachedAsyncImage

struct IconView: View {
    @Binding var userInfo:User
    @State var iconSize:CGFloat? = 70
    @State var textWidth:CGFloat = 0
    @ObservedObject var user: SessionViewModel
    @State var ads:Bool?
    
    var body: some View {
        VStack {
            if (ads ?? false || (userInfo.id != "" && userInfo.id != "")) {
                HStack(spacing:5) {
                    CachedAsyncImage(url: URL(string:"\(userInfo.icon ?? "unknown")")) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: iconSize, height: iconSize)
                            .clipShape(Circle())
                            .accessibilityIgnoresInvertColors(true)
                        
                    } placeholder: {
                        ProgressView()
                            .frame(width: iconSize, height: iconSize)
                    }.accessibilityHidden(true)
                    
                    VStack(alignment:.leading,spacing:0) {
                        HStack(spacing:5) {
                            Text(userInfo.displayname)
                                .foregroundColor(.primary)
                                .bold()
                                .font(.title2)
                                .lineLimit(1)
                            if userInfo.verification ?? false {
                                Image(systemName:"checkmark.seal.fill")
                                    .foregroundStyle(.blue)
                                    .accessibilityLabel(LocalizedStringKey("accessibility.icon.verification"))
                            }
                        }
                        if !(ads ?? false) {
                            Text("@\(userInfo.id)")
                                .foregroundStyle(.gray)
                                .lineLimit(1)
                        }
                    }.padding(.leading,3)
                    Spacer()
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    VStack {
        IconView(userInfo: .constant(SessionViewModel.previewData.userInfo), user: SessionViewModel.previewData)
            .environment(\.locale, .init(identifier: preview_lang))
    }
}
