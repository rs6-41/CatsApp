import SwiftUI
import GoogleMobileAds
import Combine


class AdData: ObservableObject {
    @Published var loader:AdLoader? = nil
    @Published var title: String?
    @Published var description: String?
    @Published var icon: String?
    @Published var button:String?
    @Published var images:[NativeAdImage?] = []
    @Published var review:Double?
    @Published var store:String?
    @Published var price:String?
    @Published var advertiser:String?
    @Published var mediaContent:MediaContent?
    @Published var delegate: AdLoad?
    @Published var nativeAd:NativeAd?
}

struct AdsView: View {
    @StateObject var adData = AdData()
    @State var hideProfile = false
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @State var post:Post? = nil
    @State var userInfo:User = NullUser
    @State var AdPost:AdPostData? = nil
    @ObservedObject var user: SessionViewModel
    @State var AdLoaded = false
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    var body: some View {
        VStack {
            if AdLoaded {
                PostView(
                    post: post,
                    userInfo: userInfo,
                    server: $user.server,
                    hideProfile: $hideProfile,
                    user: user,
                    adPost:AdPost,
                    hidePost: .constant(false),
                    previewImage:$previewImage,
                    previewImageToggle:$previewImageToggle, puns: .constant(false)
                )
                Divider()
            }
        }
        .onAppear {
            let scenes = UIApplication.shared.connectedScenes
            let windowScene = scenes.first as? UIWindowScene
            let window = windowScene?.windows.first
            let rootViewController = window?.rootViewController
            AdLoading(rootViewController: rootViewController!)
        }
        .onChange(of:adData.title) {
            makeAdPost()
        }
    }
    //MARK: AdMob広告を読み込む
    func AdLoading(rootViewController:UIViewController) {
        print("広告読み込み開始")
        let adUnitID = offlineDebugMode ? "ca-app-pub-3940256099942544/3986624511":"ca-app-pub-5026896055788725/6210975737"
        
        let loader = AdLoader(
            adUnitID: adUnitID,
            rootViewController: rootViewController,
            adTypes: [.native],
            options: []
        )
        let appDelegate = AdLoad(adData:adData)
        loader.delegate = appDelegate
        loader.load(Request())
        adData.loader = loader
        adData.delegate = appDelegate
    }
    
    //広告ポスト作成
    func makeAdPost() {
        post = Post(
            id: "",
            postID: UUID().uuidString,
            title: adData.title,
            catpunsTitle: adData.title,
            description: adData.description,
            catpuns:adData.description,
            imageURL: [],
            date: nil,
            favorite: [],
            hidden: false,
            cattype:0,
            ai: false
        )
        
        userInfo = User(
            id: "",
            ssohash: "",
            deviceToken: [],
            displayname: adData.advertiser ?? "Google Ads",
            icon: adData.icon,
            verification: false,
            hidden: false,
            profile:""
        )
        AdPost = AdPostData(
            button: adData.button,
            images: adData.images,
            review: adData.review,
            store: adData.store,
            price: adData.price,
            mediaContent: adData.mediaContent,
            nativeAd: adData.nativeAd
        )
        AdLoaded = true
    }
    
}

//広告取得
class AdLoad: NSObject, NativeAdLoaderDelegate {
    let adData: AdData
    init(adData: AdData) { self.adData = adData }

    func adLoader(_ adLoader: AdLoader, didReceive nativeAd: NativeAd) {
        DispatchQueue.main.async {
            self.adData.title = nativeAd.headline
            self.adData.description = nativeAd.body
            
            if let img = nativeAd.icon?.image {
                let icon = base64Img(img)
                self.adData.icon = icon ?? ""
            }
            
            self.adData.button = nativeAd.callToAction
            self.adData.images = nativeAd.images ?? []
            self.adData.review = nativeAd.starRating?.doubleValue
            self.adData.store = nativeAd.store
            self.adData.price = nativeAd.price
            self.adData.advertiser = nativeAd.advertiser
            self.adData.mediaContent = nativeAd.mediaContent
            self.adData.nativeAd = nativeAd
                
        }
    }

    func adLoader(
        _ adLoader: AdLoader,
        didFailToReceiveAdWithError error: Error
    ) {
        print("広告が読み込めませんでした: \(error.localizedDescription)")
    }
    
    
}



#Preview {
    AdsView(user: SessionViewModel.previewData,previewImage:.constant(""),previewImageToggle:.constant(false))
}


