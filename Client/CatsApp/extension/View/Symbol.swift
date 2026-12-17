import SwiftUI

struct Symbol: View {
    @State var systemName:String?
    @State var awesome:String?
    @State var brand:Bool?
    @State var size:CGFloat?
    @State var frame:CGFloat = 23.0
    var body: some View {
        ZStack(alignment:.center) {
            Spacer()
                .frame(width:frame,height:frame)
            if systemName != nil {
                Image(systemName:systemName ?? "")
                    .size(size)
            } else if awesome != nil {
                FontAwesome(code: awesome ?? "", size:size, brand:brand)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(width:frame,height:frame)
        .clipped()
        .accessibilityHidden(true)
    }
}

extension Image {
    @ViewBuilder
    func size(_ size:CGFloat?) -> some View {
        if size != nil {
            self.font(.system(size:size ?? 16))
        } else {
            self.font(.body)
        }
    }
}

//MARK: FontAwesome
struct FontAwesome: View {
    @State var code:String
    @State var size:CGFloat?
    @State var brand:Bool?
    
    var body: some View {
        if let scalar = UnicodeScalar(Int(code, radix: 16) ?? 0)
        {
            Text(String(scalar))
                .font(.custom(brand ?? false ? "Font Awesome 7 Brands":"Font Awesome 7 Free", size: size ?? 16))
                .fontWeight(brand ?? false ? .medium:.black)
        } else {
            Text("")
        }
    }
}

