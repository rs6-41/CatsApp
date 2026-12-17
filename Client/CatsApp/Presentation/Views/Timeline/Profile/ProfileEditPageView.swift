import SwiftUI
import PhotosUI
import CachedAsyncImage

struct ProfileEditPageView: View {
    @Environment(\.dismiss) private var dismiss
    let newUser: Bool
    @ObservedObject var user: SessionViewModel
    @Binding var userInfo: User
    @AppStorage("fcmToken") private var fcmToken = ""
    @State private var selectedIcon: PhotosPickerItem?
    @State private var model = ProfileEditViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    Form {
                        Section {
                            HStack() {
                                CachedAsyncImage(url: URL(string: model.iconURL)) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 65, height: 65)
                                        .clipShape(Circle())
                                    
                                } placeholder: {
                                    ProgressView()
                                        .frame(width: 65, height: 65)
                                }
                                PhotosPicker(selection: $selectedIcon) {
                                    Text(
                                        newUser ? "profile.edit.icon.new":"profile.edit.icon"
                                    )
                                }.task(id: selectedIcon) {
                                    await model.select(selectedIcon, server: user.server)
                                }
                                .padding(.horizontal,5)
                                Spacer()
                            }.frame(maxWidth: .infinity)
                                .alignmentGuide(.listRowSeparatorLeading) { _ in
                                        .zero
                                }
                            HStack() {
                                Text("profile.edit.id")
                                    .frame(width:55, alignment: .leading)
                                    .bold()
                                Spacer()
                                HStack(spacing:2) {
                                    Text("@")
                                        .foregroundStyle(.gray)
                                    TextField("profile.edit.form.id",text: $model.id)
                                        .disabled(!newUser)
                                        .foregroundStyle(newUser ? Color.primary:Color.gray)
                                }
                            }
                            HStack() {
                                Text("profile.edit.name")
                                    .frame(width:55, alignment: .leading)
                                    .bold()
                                Spacer()
                                TextField("profile.edit.form.name",text: $model.name)
                            }
                            HStack() {
                                Text("profile.edit.profile")
                                    .frame(width:55, alignment: .leading)
                                    .bold()
                                Spacer()
                                TextField(
                                    "profile.edit.form.profile",
                                    text: $model.profile,
                                    axis: .vertical
                                )
                            }
                        } footer: {
                            VStack() {
                                Button(action: {
                                    Task {
                                        if let saved = await model.save(session: user, token: fcmToken, newUser: newUser) {
                                            userInfo = saved
                                            user.userInfo = saved
                                            dismiss()
                                        }
                                    }
                                }) {
                                    Text(LocalizedStringKey("done"))
                                        .padding(.vertical,8)
                                        .bold()
                                        .frame(width:300)
                                }.glassEffectProminent(Color.accentColor)
                                if !newUser {
                                    Button(action: {
                                        dismiss()
                                    }) {
                                        Text(LocalizedStringKey("cancel"))
                                    }
                                    .padding(.top,8)
                                }
                            }.frame(maxWidth:.infinity)
                                .padding(.top,8)
                        }
                    }.contentMargins(.top, 0)
                        .keyboardDone()
                }.navigationTitle(
                    newUser ? "profile.edit.title.new":"profile.edit.title"
                )
                .navigationBarTitleDisplayMode(.inline)
                .onAppear { if !newUser { model.populate(userInfo) } }
                .disabled(model.loading)

                if model.loading {
                    LoadingView()
                        .frame(maxWidth:.infinity,maxHeight: .infinity)
                }
            }
        }.alert(LocalizedStringKey("Error"), isPresented: $model.showAlert) {
        } message: {
            Text(model.alertMessage)
        }
    }
}

#Preview {
    ProfileEditPageView(
        newUser: false,
        user: SessionViewModel.previewData,
        userInfo: .constant(SessionViewModel.previewData.userInfo)
    )
}
