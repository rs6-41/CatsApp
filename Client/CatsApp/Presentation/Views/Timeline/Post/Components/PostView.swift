import SwiftUI
import CachedAsyncImage
import NaturalLanguage
import GoogleMobileAds
import WidgetKit

struct AdPostData: Identifiable {
    var id = UUID()
    let button:String?
    let images:[NativeAdImage?]
    let review:Double?
    let store:String?
    let price:String?
    let mediaContent:MediaContent?
    let nativeAd:NativeAd?
}

struct PostView: View {
    @Environment(\.colorScheme) var colorScheme
    @State var post:Post?
    @State private var model = PostViewModel()
    private var favorited: Bool { model.favorites.contains(user.userInfo.id) }
    @State var userInfo:User
    @Binding var server:String
    @Binding var hideProfile:Bool
    @State  var ads:Bool?
    @ObservedObject var user: SessionViewModel
    @State var languageCode = ""
    @State var userLang = NSLocale.current.language.languageCode!.identifier
    @State var adPost: AdPostData?
    @Environment(\.openURL) var openURL
    @State private var showAlert = false
    @State private var showDeleteAlert = false
    @State private var alertMessage:LocalizedStringKey = ""
    @Binding var hidePost:Bool

    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @AppStorage("devmode") var DevMode = 0
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var puns:Bool
    
    let nullDate = Calendar(identifier: .gregorian).date(
        from: DateComponents(
            year: 1970,
            month: 1,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0
        )
    )
    
    var body: some View {
        
            HStack {
                VStack(alignment:.leading) {
                    if !hideProfile {
                        if adPost == nil {
                            ViewThatFits(in: .horizontal) {
                                if dynamicTypeSize.isAccessibilitySize {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack(alignment: .top, spacing: 12) {
                                            NavigationLink(
                                                destination: ProfilePageView(
                                                    user: user,
                                                    userInfo: $userInfo,
                                                    previewImage: $previewImage,
                                                    previewImageToggle: $previewImageToggle,
                                                    puns: $puns
                                                )
                                            ) {
                                                IconView(
                                                    userInfo: $userInfo,
                                                    iconSize: 50,
                                                    user: user
                                                )
                                                .foregroundColor(.primary)
                                                .padding(.bottom, 5)
                                                .accessibilityHint(LocalizedStringKey("accessibility.post.profile"))
                                            }
                                            .disabled(hideProfile)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .layoutPriority(1)

                                            if userInfo.id == user.userInfo.id {
                                                Button(action: {
                                                    showDeleteAlert = true
                                                    alertMessage = "post.delete.alert.description"
                                                }) {
                                                    Image(systemName: "trash.fill")
                                                        .foregroundStyle(.gray)
                                                        .font(.title2)
                                                        .padding(.top, 5)
                                                }
                                                .accessibilityAddTraits(.isButton)
                                                .accessibilityLabel(LocalizedStringKey("accessibility.post.delete"))
                                                .sensoryFeedback(.warning, trigger: showDeleteAlert) { _, new in
                                                    new == true
                                                }
                                                .sensoryFeedback(.success, trigger: hidePost) { _, new in
                                                    new == true
                                                }
                                            }
                                        }

                                        if let date = post?.dateValue {
                                            Text(date, style: .date)
                                                .foregroundStyle(.gray)
                                                .lineLimit(1)
                                                .fixedSize(horizontal: true, vertical: false)
                                                .frame(maxWidth: .infinity, alignment: .trailing)
                                        }
                                    }
                                }

                                HStack(alignment: .top, spacing: 12) {
                                    NavigationLink(
                                        destination: ProfilePageView(
                                            user: user,
                                            userInfo: $userInfo,
                                            previewImage: $previewImage,
                                            previewImageToggle: $previewImageToggle,
                                            puns: $puns
                                        )
                                    ) {
                                        IconView(
                                            userInfo: $userInfo,
                                            iconSize: 50,
                                            user: user
                                        )
                                        .foregroundColor(.primary)
                                        .padding(.bottom, 5)
                                        .accessibilityHint(LocalizedStringKey("accessibility.post.profile"))
                                    }
                                    .disabled(hideProfile)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .layoutPriority(1)

                                    VStack(alignment: .trailing, spacing: 6) {
                                        if let date = post?.dateValue {
                                            Text(date, style: .date)
                                                .foregroundStyle(.gray)
                                                .lineLimit(1)
                                                .fixedSize(horizontal: true, vertical: false)
                                                .minimumScaleFactor(0.8)
                                        }

                                        if userInfo.id == user.userInfo.id {
                                            Button(action: {
                                                showDeleteAlert = true
                                                alertMessage = "post.delete.alert.description"
                                            }) {
                                                Image(systemName: "trash.fill")
                                                    .foregroundStyle(.gray)
                                                    .font(.title2)
                                                    .padding(.top, 5)
                                            }
                                            .accessibilityAddTraits(.isButton)
                                            .accessibilityLabel(LocalizedStringKey("accessibility.post.delete"))
                                            .sensoryFeedback(.warning, trigger: showDeleteAlert) { _, new in
                                                new == true
                                            }
                                            .sensoryFeedback(.success, trigger: hidePost) { _, new in
                                                new == true
                                            }
                                        }
                                    }
                                    .layoutPriority(0)
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(alignment: .top, spacing: 12) {
                                        NavigationLink(
                                            destination: ProfilePageView(
                                                user: user,
                                                userInfo: $userInfo,
                                                previewImage: $previewImage,
                                                previewImageToggle: $previewImageToggle,
                                                puns: $puns
                                            )
                                        ) {
                                            IconView(
                                                userInfo: $userInfo,
                                                iconSize: 50,
                                                user: user
                                            )
                                            .foregroundColor(.primary)
                                            .padding(.bottom, 5)
                                            .accessibilityHint(LocalizedStringKey("accessibility.post.profile"))
                                            .contentShape(Rectangle())
                                            .contextMenu(menuItems: {
                                                Button {
                                                } label: {
                                                    Label("プロフィールを見る", systemImage: "person.crop.circle")
                                                }
                                            }, preview: {
                                                ProfilePageView(
                                                    user: user,
                                                    userInfo: $userInfo,
                                                    previewImage: $previewImage,
                                                    previewImageToggle: $previewImageToggle,
                                                    puns: $puns
                                                )
                                            })
                                        }
                                        .disabled(hideProfile)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .layoutPriority(1)

                                        if userInfo.id == user.userInfo.id {
                                            Button(action: {
                                                showDeleteAlert = true
                                                alertMessage = "post.delete.alert.description"
                                            }) {
                                                Image(systemName: "trash.fill")
                                                    .foregroundStyle(.gray)
                                                    .font(.title2)
                                                    .padding(.top, 5)
                                            }
                                            .accessibilityAddTraits(.isButton)
                                            .accessibilityLabel(LocalizedStringKey("accessibility.post.delete"))
                                            .sensoryFeedback(.warning, trigger: showDeleteAlert) { _, new in
                                                new == true
                                            }
                                            .sensoryFeedback(.success, trigger: hidePost) { _, new in
                                                new == true
                                            }
                                        }
                                    }

                                    if let date = post?.dateValue {
                                        Text(date, style: .date)
                                            .foregroundStyle(.gray)
                                            .lineLimit(1)
                                            .fixedSize(horizontal: true, vertical: false)
                                            .frame(maxWidth: .infinity, alignment: .trailing)
                                    }
                                }
                            }
                        } else {
                                IconView(
                                    userInfo: $userInfo,
                                    user: user,
                                    ads:true
                                ).frame(maxWidth:100)
                                .foregroundColor(.primary)
                                .padding(.bottom,5)
                        }
                    }
                    HStack {
                        if post?.cattype != 0 {
                            let key = "cat.name.\(post?.cattype ?? 0)"
                            NavigationLink{
                                ScrollView {
                                    Timeline(user: user, getID:nil,previewImage:$previewImage,previewImageToggle:$previewImageToggle,reloading:.constant(false),sortType:"cattype",sortText: "\(post?.cattype ?? 0)", puns: $puns)
                                }
                                .toolbar {
                                    ToolbarItem(placement: .principal) {
                                        HStack(spacing:0) {
                                            if !dynamicTypeSize.isAccessibilitySize {
                                                Symbol(systemName:"cat.fill",size:12)
                                            }
                                            Text(NSLocalizedString(key,tableName: "CatNames",bundle: .main,value: key,comment: ""))
                                                .bold()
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
                            } label: {
                            HStack(spacing:0) {
                                if !dynamicTypeSize.isAccessibilitySize {
                                    Symbol(systemName:"cat.fill",size:12)
                                }
                                Text(
                                    NSLocalizedString(
                                        key,
                                        tableName: "CatNames",
                                        bundle: .main,
                                        value: key,
                                        comment: ""
                                    )
                                )
                                .bold()
                            }.foregroundStyle(Color(UIColor(.primary)))
                            .font(.footnote)
                            .padding(.vertical,3)
                            .padding(.horizontal,10)
                            .background(
                                Capsule()
                                    .fill(accessibilityContrast == .standard ? (colorScheme == .light ? Color.orange:Color.indigo) : (colorScheme == .light ? Color.yellow:Color.indigo))
                                    .glassEffect(true)
                            )
                            }
                        }
                        Spacer()
                        if adPost != nil {
                            Text(LocalizedStringKey("post.ads"))
                                .bold()
                                .foregroundStyle(.gray)
                        } else if (post?.ai) ?? false {
                            HStack(spacing:0) {
                                Symbol(
                                    systemName:"exclamationmark.triangle.fill"
                                )
                                .padding(.trailing,1)
                                Text(LocalizedStringKey("post.ai"))
                                    .bold()
                            }
                            .foregroundStyle(.yellow)
                            .font(.footnote)
                            .padding(.vertical,3)
                            .padding(.horizontal,10)
                            .background(
                                Capsule()
                                    .fill(Color.blue)
                            )
                        }
                    }
                    HStack {
                        Text(puns ? post?.catpunsTitle ?? "meow":post?.title ?? "unknown")
                            .bold()
                            .font(.title)
                    }
                    Text(puns ? post?.catpuns ?? "meow meow":post?.description ?? "unknown")
                        .onAppear() {
                            let recognizer = NLLanguageRecognizer()
                            recognizer.processString(post?.description ?? "")
                            languageCode = recognizer.dominantLanguage?.rawValue ?? userLang
                        }
                    if #available(iOS 18.0, *) {
                        if languageCode != userLang && languageCode != "" {
                            let trText = (post?.title ?? "") + "\n" + (
                                post?.description ?? ""
                            )
                            TranslationView(
                                text:trText,
                                languageCode: languageCode
                            )
                        }
                    }
                    if post?.imageURL.count != 0 {
                        PostImageView(post:$post,previewImage:$previewImage,previewImageToggle: $previewImageToggle)
                    }
                    if adPost != nil {
                        VStack {
                            if adPost?.mediaContent != nil {
                                AdMediaView(
                                    mediaContent: adPost?.mediaContent,
                                    size: 300,
                                    nativeAd: (adPost?.nativeAd)!
                                )
                                .frame(width:300,height:300)
                                .background(.red)
                            }
                            if adPost?.button != nil {
                                ZStack(alignment:.leading) {
                                    Button(action: {
                                    }) {
                                        Text(adPost?.button ?? "Open")
                                    }.buttonStyle(.borderedProminent)
                                }
                            }
                        }
                    }
                    if adPost == nil {
                        HStack {
                            if DevMode == 1 {
                                VStack(alignment:.leading, spacing:5) {
                                    HStack(spacing:0) {
                                        Text("ID: ")
                                        Text(post!.postID)
                                            .textSelection(.enabled)
                                            .lineLimit(1)
                                    }
                                    HStack(spacing:0) {
                                        Text("key: ")
                                        Text(user.userIdentifier ?? "")
                                            .textSelection(.enabled)
                                            .lineLimit(1)
                                    }
                                }
                                .foregroundColor(.gray)
                                .font(.caption)
                            }
                            Spacer()
                            Group {
                                //いいね
                                Button(action: {
                                    Task {
                                        await model.toggle(post, actor: user.userInfo.id, server: server)
                                    }
                                }) {
                                    Image(systemName: favorited ? "heart.fill":"heart")
                                    .foregroundStyle(favorited ? .pink:.gray)
                                    .font(.system(size:25))
                                }.sensoryFeedback(.selection, trigger: favorited) { _, new in
                                    new == true
                                }
                                .accessibilityAddTraits(.isButton)
                                .accessibilityLabel(favorited ? LocalizedStringKey("accessibility.post.favorite.cancel"):LocalizedStringKey("accessibility.post.favorite"))
                                .disabled(model.isUpdating)
                                Text("\(model.favorites.count)")
                                    .foregroundStyle(.gray)
                                    .accessibilityLabel(LocalizedStringKey("accessibility.post.favorite.count"))
                                    .accessibilityValue(LocalizedStringKey("accessibility.post.favorite.count.\(model.favorites.count)"))
                                    .accessibilityAddTraits(.updatesFrequently)
                            }
                        }
                        .font(.title2)
                    }
                }.padding(.horizontal,15)
            }.accessibilityElement(children: .contain)
            .onAppear() {
                model.configure(post)
            }
            .task(id: post?.postID) {
                await model.updateWidget(post: post, author: userInfo)
            }
            .alert(LocalizedStringKey("Error"), isPresented: $showAlert) {
            } message: {
                Text(alertMessage)
            }
            .alert(
                LocalizedStringKey("post.delete.alert.title"),
                isPresented: $showDeleteAlert
            ) {
                Button(LocalizedStringKey("cancel") , role: .cancel) {}
                Button(LocalizedStringKey("ok") , role: .destructive) {
                    delPost()
                }
            } message: {
                Text(alertMessage)
            }
            .dynamicTypeSize(DynamicTypeSize.xSmall...DynamicTypeSize.accessibility4)
    }
    
    //削除処理
    func delPost() {
        Task {
            if post != nil {
                let key = user.userInfo.ssohash
                let success = await model.delete(key: key, server: server)
                if success == nil {
                    hidePost = true
                } else {
                    showAlert = true
                    alertMessage = "post.delete.error：\(success ?? "")"
                }
            }
        }
    }
}

#Preview {
    PostView(
        post: SessionViewModel.previewData.posts[0] as Post?,
        userInfo:SessionViewModel.previewData.userInfo,
        server: .constant("https://cat.rs6apps.com/API"),
        hideProfile: .constant(false),
        user: SessionViewModel.previewData,
        hidePost: .constant(false),
        previewImage:.constant(""),
        previewImageToggle:.constant(false), puns: .constant(false)
    )
}


//Google広告
struct AdMediaView: UIViewRepresentable {
    let mediaContent: MediaContent?
    let size:Int
    let nativeAd: NativeAd

    func makeUIView(context: Context) -> NativeAdView {
        let nativeAdView = NativeAdView()
        nativeAdView.translatesAutoresizingMaskIntoConstraints = false
        
        let mediaView = MediaView()
        mediaView.contentMode = .scaleAspectFit
        mediaView.isUserInteractionEnabled = true
        mediaView.translatesAutoresizingMaskIntoConstraints = false
        
        nativeAdView.addSubview(mediaView)
        nativeAdView.mediaView = mediaView
        
        mediaView.widthAnchor
            .constraint(equalToConstant: CGFloat(size)).isActive = true
        mediaView.heightAnchor
            .constraint(equalToConstant: CGFloat(size)).isActive = true
        mediaView.topAnchor
            .constraint(equalTo: nativeAdView.topAnchor).isActive = true
        mediaView.bottomAnchor
            .constraint(equalTo: nativeAdView.bottomAnchor).isActive = true
        mediaView.leadingAnchor
            .constraint(equalTo: nativeAdView.leadingAnchor).isActive = true
        mediaView.trailingAnchor
            .constraint(equalTo: nativeAdView.trailingAnchor).isActive = true
        return nativeAdView
    }

    func updateUIView(_ uiView: NativeAdView, context: Context) {
        uiView.nativeAd = nativeAd
        uiView.mediaView?.mediaContent = mediaContent
        
        DispatchQueue.main.async {
            uiView.layoutIfNeeded()
        }
    }
}
