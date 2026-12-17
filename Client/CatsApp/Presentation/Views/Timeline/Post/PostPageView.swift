import SwiftUI

struct PostPageView: View {
    @ObservedObject var user: SessionViewModel
    @State var postID: String

    @State private var model = TimelineViewModel()

    @Binding var previewImage: String
    @Binding var previewImageToggle: Bool

    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @Binding var puns:Bool

    var body: some View {
        ScrollView {
            if model.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .padding()

            } else if model.showNotFound {
                Text("post.page.notfound")
                    .foregroundColor(.secondary)
                    .padding()

            } else if let post = model.posts.first {
                TLPost(
                    user: user,
                    getID: nil,
                    hideProfile: .constant(false),
                    post: post,
                    previewImage: $previewImage,
                    previewImageToggle: $previewImageToggle,
                    puns: $puns
                )
            }
        }
        .navigationTitle(LocalizedStringKey("post.page.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: postID) {
            await model.load(PostQuery(server: user.server, postID: postID, offline: offlineDebugMode))
        }
    }
}
