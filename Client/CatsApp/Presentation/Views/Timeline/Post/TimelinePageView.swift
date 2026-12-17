import SwiftUI

struct TimelinePageView: View {
    @State var loading = true
    @ObservedObject var user: SessionViewModel
    @State var isOpenUpView:Bool = false
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @State var reloading = true
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Binding var puns:Bool
    var body: some View {
        ZStack {
            Timeline(user: user, getID:nil,previewImage:$previewImage,previewImageToggle:$previewImageToggle,reloading:$reloading,sortType:nil,sortText: nil,puns:$puns)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        isOpenUpView = true
                    } label: {
                        ZStack {
                            Circle()
                                .frame(width:70,height:70)
                            Symbol(awesome: "f1b0", size: 50, frame: 70)
                                .foregroundStyle(Color.white)
                                .dynamicTypeSize(DynamicTypeSize.xSmall...DynamicTypeSize.xxLarge)
                        }
                    }.glassEffect(true,color:accessibilityContrast == .standard ? Color.blue:Color.indigo)
                    Spacer()
                        .frame(width:25)
                }
                .accessibilitySortPriority(999)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(LocalizedStringKey("accessibility.post.button"))
                Spacer()
                    .frame(height:25)
            }.navigationDestination(isPresented: $isOpenUpView) {
                UploadView(user: user)
            }
            .sensoryFeedback(.impact, trigger: isOpenUpView) { _, new in
                new == true
            }
        }.onAppear() {
            reloading = true
        }
    }
}

#Preview {
    TimelinePageView(user: SessionViewModel.previewData,previewImage:.constant(""),previewImageToggle:.constant(false), puns: .constant(false))
}
