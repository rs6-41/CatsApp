import SwiftUI

struct ProfilePageView: View {
    @ObservedObject var user: SessionViewModel
    @State private var model = ProfileViewModel()
    @State var edit = false
    @State private var showToolbarTitle = false
    @Binding var userInfo:User
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @State var reloading = true
    @Binding var puns:Bool
    var body: some View {
        ZStack {
            if !userInfo.id.isEmpty {
                ScrollView {
                    GeometryReader { geo in
                        Spacer()
                            .onChange(
                                of: geo.frame(in: .global).minY
                            ) { oldValue, newValue in
                                if newValue < -50 {
                                    withAnimation {
                                        showToolbarTitle = true
                                    }
                                } else {
                                    withAnimation {
                                        showToolbarTitle = false
                                    }
                                }
                            }
                    }.frame(height:0)
                    ProfileView(userInfo: $userInfo,edit: edit, user: user)
                    Timeline(
                        user: user,
                        getID: userInfo.id,
                        hideProfile: false,previewImage:$previewImage,previewImageToggle:$previewImageToggle,reloading:$reloading,
                        sortType:nil,
                        sortText: nil, puns: $puns
                    )
                }
            } else {
                LoadingView()
            }
        }
        .task(id: userInfo.id) { await refresh() }
        .refreshable {
            reloading = true
            await refresh()
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                if showToolbarTitle {
                    VStack(spacing:0) {
                        HStack(spacing:5) {
                            Text(userInfo.displayname)
                                .bold()
                                .lineLimit(1)
                                .foregroundStyle(.primary)
                            if userInfo.verification ?? false {
                                Symbol(systemName:"checkmark.seal.fill")
                                    .foregroundStyle(.blue)
                                    .font(.callout)
                            }
                        }
                        Text("@\(userInfo.id)")
                            .foregroundStyle(.gray)
                            .lineLimit(1)
                            .font(.subheadline)
                    }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                if userInfo.id == user.userInfo.id {
                    Button(action: {
                        edit = true
                    }) {
                        Text("profile.edit")
                            .bold()
                            .lineLimit(1)
                    }
                    .sheet(
isPresented: $edit,
content: {
    ProfileEditPageView(
        newUser: false,
        user:user,
        userInfo: $userInfo
    )
})
                }
            }
        }
    }
    private func refresh() async {
        await model.load(id: userInfo.id, server: user.server, preserving: userInfo)
        if let info = model.info, info.id == userInfo.id { userInfo = info }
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
