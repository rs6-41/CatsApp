import SwiftUI

struct Timeline: View {
    @ObservedObject var user: SessionViewModel
    var getID: String?
    @State private var model = TimelineViewModel()
    @State var hideProfile = false
    @AppStorage("offlineDebugMode") var offlineDebugMode = false
    private var query: PostQuery {
        PostQuery(server: user.server, author: getID, columns: sortType, text: sortText, offline: offlineDebugMode)
    }
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @Binding var reloading:Bool

    var sortType:String?
    var sortText:String?
    @Binding var puns:Bool
    
    var body: some View {
        ScrollView {
            Divider()
            if model.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(1.5)
                    .frame(width:100)
            } else if model.posts.isEmpty {
                Text(LocalizedStringKey("timeline.no.posts"))
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ForEach(
                    Array(model.posts.enumerated()),
                    id: \.element.postID
                ) {index,post in
                    VStack {
                        TLPost(
                            user: user,
                            hideProfile: $hideProfile,
                            post: post,previewImage:$previewImage,previewImageToggle:$previewImageToggle, puns: $puns
                        )
                        //広告を注入
                        /*
                        if (index + 1) % 10 == 0 && index != posts.count - 1 {
                            AdsView(user: user,previewImage:$previewImage,previewImageToggle:$previewImageToggle)
                                .padding(.vertical, 10)
                        }
                         */
                    }
                }
                .onAppear {
                    if getID != nil {
                        hideProfile = true
                    }
                }
            }
        }
        .task(id: query) {
            await model.load(query)
            if !Task.isCancelled { reloading = false }
        }
        .onChange(of: reloading) {
            if reloading {
                Task {
                    await model.load(query)
                    reloading = false
                }
            }
        }
        .refreshable { await model.load(query) }
    }
}

#Preview {
    Timeline(user:SessionViewModel.previewData, getID: "",previewImage:.constant(""),previewImageToggle:.constant(false), reloading: .constant(false),sortType:nil,sortText:nil, puns: .constant(false))
}


//MARK: ForEach内で各項目の投稿を取得
struct TLPost: View {
    @ObservedObject var user: SessionViewModel
    @State var getID: String?
    @Binding var hideProfile:Bool
    let post: Post
    @State private var model = ProfileViewModel()
    private var userInfo: User { model.info ?? NullUser }
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @State var hidePost = false
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @AppStorage("hideAI") var hideAI = false
    @Binding var puns:Bool
    
    var body: some View {
        if !hidePost && post.hidden != true {
            ZStack {
                if model.info == nil {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                } else {
                    if !(userInfo.hidden ?? false) {
                        if !(hideAI && post.ai ?? false) {
                            VStack {
                                PostView(
                                    post: post,
                                    userInfo: userInfo.id.isEmpty ? NullUser : userInfo,
                                    server: $user.server,
                                    hideProfile: $hideProfile,
                                    user: user,
                                    hidePost: $hidePost,previewImage:$previewImage,previewImageToggle:$previewImageToggle,
                                    puns:$puns
                                )
                                .padding(.vertical, 10)
                                Divider()
                            }
                        }
                    }
                }
            }
            .task(id: post.id) {
                await model.load(id: post.id, server: user.server, offline: offlineDebugMode)
            }
        }
    }
}
