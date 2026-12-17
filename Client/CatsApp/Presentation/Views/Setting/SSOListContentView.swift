import SwiftUI

struct SSOListContentView: View {
    @State var serviceName:String
    var body: some View {
        Group {
            if (serviceName == "email") {
                Symbol(systemName:"envelope")
                    .foregroundStyle(.blue)
                    .font(.system(size:20))
                Text(LocalizedStringKey("setting.account.ssotype.email"))
            } else if (serviceName == "apple") {
                Symbol(systemName:"apple.logo")
                    .font(.system(size:20))
                Text(LocalizedStringKey("setting.account.ssotype.apple"))
            } else if (serviceName == "google") {
                Image("google")
                    .resizable()
                    .scaledToFill()
                    .frame(width:25,height:25)
                Text(LocalizedStringKey("setting.account.ssotype.google"))
            } else if (serviceName == "debug") {
                Symbol(systemName:"ant.circle.fill")
                    .foregroundStyle(.purple)
                    .font(.system(size:20))
                Text(LocalizedStringKey("setting.account.ssotype.debug"))
            } else {
                Text(serviceName)
            }
        }.accessibilityHidden(true)
        .dynamicTypeSize(DynamicTypeSize.xSmall...DynamicTypeSize.xLarge)
    }
}

#Preview {
    SSOListContentView(serviceName:"email")
}
