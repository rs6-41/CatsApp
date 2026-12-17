import SwiftUI
import PhotosUI

struct UploadView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var user: SessionViewModel
    @State private var model = UploadViewModel()
    @State private var selectedItems: [PhotosPickerItem] = []
    private let allCatType = 22

    var body: some View {
        ZStack {
            Form {
                Group {
                    if (user.userInfo.id != "") {
                        Section() {
                            IconView(userInfo: $user.userInfo, user: user)
                                .padding(.horizontal,10)
                                .accessibilityAddTraits(.isStaticText)
                        }
                    }
                    Section() {
                        //タイトル
                        TextField(LocalizedStringKey("upload.form.title"), text: $model.title)
                            .bold()
                        //品種の選択
                        Picker(
                            LocalizedStringKey("upload.form.select.cat"),
                            selection: $model.selectionCatValue
                        ) {
                            ForEach(0 ..< allCatType+1, id: \.self) { num in
                                let key = "cat.name.\(num)"
                                Text(
                                    NSLocalizedString(
                                        key,
                                        tableName: "CatNames",
                                        bundle: .main,
                                        value: key,
                                        comment: ""
                                    )
                                )
                            }
                        }
                        //画像の選択
                        VStack {
                            PhotosPicker(selection: $selectedItems,maxSelectionCount: 4,matching: .images) {
                                Text(LocalizedStringKey("upload.form.image"))
                            }
                            .task(id: selectedItems) { await model.select(selectedItems) }
                            if model.selectedImages != [] {
                                ForEach(model.selectedImages, id: \.self) { img in
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 200)
                                }
                            }
                        }
                        //説明入力
                        HStack {
                            TextField(
                                LocalizedStringKey("upload.form.description"),
                                text: $model.description,
                                axis: .vertical
                            )
                        }
                        //AIフラグ
                        Toggle(isOn:$model.ai) {
                            Text(LocalizedStringKey("upload.form.ai"))
                        }
                        //送信
                        Button(action: {
                            closeKeyboard()
                            Task {
                                await model.submit(accountID: user.userInfo.id, identifier: user.userIdentifier ?? "", server: user.server)
                                if model.isUploaded { dismiss() }
                            }
                        }) {
                            Text(LocalizedStringKey("upload.form.submit"))
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                        .glassEffectProminent(Color.accentColor)
                        .sensoryFeedback(.impact, trigger: model.isUploaded) { _, new in
                            new == true
                        }
                        .sensoryFeedback(.error, trigger: model.isUploadError) { _, new in
                            new == true
                        }
                    }
                }.accessibilityElement(children: .contain)
            }
            .environment(\.defaultMinListRowHeight, 1)
            .alignmentGuide(.listRowSeparatorLeading) { _ in
                    .zero
            }
            .listSectionSpacing(.compact)
            .contentMargins(.top, 0)
            .navigationTitle(LocalizedStringKey("upload.navigation_title"))
            .navigationBarTitleDisplayMode(.inline)
            .alert(LocalizedStringKey("Error"), isPresented: $model.showAlert) {
            } message: {
                Text(model.alertMessage)
            }
            .keyboardDone()
            .disabled(model.loading)
            if model.loading {
                LoadingView().edgesIgnoringSafeArea(.all)
            }
        }
    }
}

#Preview {
    UploadView(user:SessionViewModel.previewData)
}
