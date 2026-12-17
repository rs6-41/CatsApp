import SwiftUI
import ImageViewerRemote
import Photos

struct TopView: View {
    @ObservedObject var user: SessionViewModel
    @State var loginModal = false
    @State var edit:Bool = true
    @State private var model = ImageViewModel()
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @Binding var newUser:Bool
    
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @Environment(\.openURL) var openURL
    @Environment(\.scenePhase) private var scenePhase

    let settingURL = URL(string: UIApplication.openSettingsURLString)!
    
    @Binding var openPost:Bool
    @Binding var openPostID:String
    
    @AppStorage("puns") var puns:Bool = false
    
    //機能フラグ
    @AppStorage("flag_account_signin") var flag_account_signin = true
    @AppStorage("flag_saveImage") var flag_saveImage = true
    
    var body: some View {
        NavigationStack {
            if user.userIdentifier != nil {
                TimelinePageView(
                    user: user,
                    previewImage:$previewImage,
                    previewImageToggle:$previewImageToggle,
                    puns:$puns
                )
                .navigationDestination(isPresented: $openPost) {
                    PostPageView(user: user, postID: openPostID, previewImage: $previewImage, previewImageToggle: $previewImageToggle, puns: $puns)
                        .accessibilityHidden(true)
                }
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        HStack {
                            Spacer()
                            VStack {
                                if offlineDebugMode {
                                    HStack {
                                        Symbol(awesome:"e490")
                                        Text("debug.offline.on")
                                    }
                                    .foregroundStyle(.red)
                                    .bold()
                                }
                                HeaderLogoView()
                            }
                            Spacer()
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            puns.toggle()
                        }) {
                            Image(puns ? "cat.rotate.fill":"cat.rotate")
                                .foregroundStyle(puns ? Color.white:.primary)
                        }
                        .buttonStyle(.borderedProminent)
                        .tintToggle(puns,on:Color.green,off:Color.clear)
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                    .alert(LocalizedStringKey("Error"), isPresented: $model.showAlert) {
                        if model.message == "saveImage.request.authority" {
                            Button(LocalizedStringKey("cancel")){
                                model.showAlert = false
                            }
                            Button(LocalizedStringKey("saveImage.request.authority.openSetting")){
                                openURL(settingURL)
                                model.showAlert = false
                            }
                        }
                    } message: {
                        Text(model.message)
                    }
            }
        }
        .navigationViewStyle(.stack)
            .overlay(
                ZStack {
                    ImageViewerRemote(
                        imageURL: $previewImage,
                        viewerShown: $previewImageToggle
                    ).accessibilityAddTraits(.isImage)
                    if flag_saveImage {
                        if previewImageToggle {
                            HStack(spacing:0) {
                                Spacer()
                                VStack(spacing:0) {
                                    Button(action: {
                                        Task { await model.save(previewImage) }
                                    }) {
                                        Image(systemName:"square.and.arrow.down")
                                            .foregroundStyle(.white)
                                            .font(.system(size:25))
                                            .padding(.horizontal)
                                    }.accessibilityLabel(LocalizedStringKey("accessibility.saveImage"))
                                    .keyboardShortcut("s", modifiers: [.command])
                                    Spacer()
                                }
                            }
                        }
                    }
                    if model.saved {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black)
                                .opacity(0.5)
                            VStack {
                                Image(systemName:"checkmark")
                                    .font(.system(size:50))
                                Text("saveImage.done")
                                    .padding(.top,15)
                            }.foregroundStyle(.white)
                        }
                        .onAppear() {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                withAnimation {
                                    model.saved = false
                                }
                            }
                        }
                        .frame(width:200, height: 200)
                    }
                }.frame(maxWidth:.infinity,maxHeight:.infinity)
            )
    }
    
}

#Preview {
    TopView(user: SessionViewModel.previewData, newUser: .constant(false),
            previewImage:.constant(""),
            previewImageToggle:.constant(false), openPost: .constant(false),openPostID: .constant(""))
}
