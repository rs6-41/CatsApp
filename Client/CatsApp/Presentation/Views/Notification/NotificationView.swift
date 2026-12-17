import SwiftUI

struct NotificationView: View {
    @ObservedObject var user: SessionViewModel
    @State private var model = NotificationViewModel()
    @Binding var previewImage: String
    @Binding var previewImageToggle: Bool

    @AppStorage("puns") var puns = false
    var body: some View {
        NavigationStack {
            if !model.items.isEmpty {
                List {
                    ForEach(model.items) { nt in
                        NavigationLink {
                            PostPageView(
                                user: user,
                                postID:nt.postid,
                                previewImage:$previewImage,
                                previewImageToggle:$previewImageToggle,
                                puns: $puns
                            )
                        } label: {
                            HStack {
                                if nt.type == "fav" {
                                    Image(systemName:"heart.fill")
                                        .foregroundStyle(.red)
                                        .accessibilityHidden(true)
                                        .dynamicTypeSize(DynamicTypeSize.xSmall...DynamicTypeSize.large)
                                    Text(
                                        "notification.title.fav:\(nt.sender)"
                                    )
                                }
                            }
                        }.listRowBackground(
                            nt.readed ? nil:Color.blue
                                .opacity(0.2)
                        )
                    }
                }.listStyle(.plain)
                .navigationTitle(LocalizedStringKey("notification"))
                .navigationBarTitleDisplayMode(.inline)
            } else {
                ScrollView {
                        if model.isLoading {
                            LoadingView()
                                .frame(maxWidth:.infinity,maxHeight:.infinity)
                                .edgesIgnoringSafeArea(.all)
                        } else {
                            VStack {
                                Spacer()
                                Text(LocalizedStringKey("notification.none"))
                                    .foregroundStyle(.gray)
                                Spacer()
                            }
                            .frame(maxWidth:.infinity,maxHeight:.infinity)
                            .edgesIgnoringSafeArea(.all)
                        }
                }
            }
        }
        .task(id: user.userInfo.id) { await model.load(id: user.userInfo.id, server: user.server) }
        .refreshable { await model.load(id: user.userInfo.id, server: user.server) }
    }
}

#Preview {
    ProfilePageView(
        user:SessionViewModel.previewData, userInfo:
                .constant(SessionViewModel.previewData.userInfo),previewImage:
                .constant(""),previewImageToggle:
                .constant(false),
        puns: .constant(false)
    )
}
