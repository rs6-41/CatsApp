import SwiftUI

struct SearchView: View {
    @State var searchText: String = ""
    @State var searchBoxText: String = ""
    @State var searchType: String = "title,description,cattype" //"id","title","description","cattype","postid"
    @ObservedObject var user: SessionViewModel
    @State var isOpenUpView:Bool = false
    @Binding var previewImage:String
    @Binding var previewImageToggle:Bool
    @State var reloading = false
    @AppStorage("puns") var puns:Bool = false
    @State var catNameLocalize:Dictionary<String, String> = [:]
    
    var body: some View {
        NavigationStack {
            VStack {
                if searchText == "" {
                    VStack {
                        Image(systemName:"magnifyingglass")
                            .font(.system(size:70))
                            .accessibilityHidden(true)
                        Text("search.text.wait")
                    }
                    .foregroundStyle(.gray)
                } else {
                    ScrollView {
                        Timeline(user: user, getID:nil,previewImage:$previewImage,previewImageToggle:$previewImageToggle,reloading:$reloading,sortType:searchType,sortText: searchText, puns: $puns)
                    }
                }
            }
            .navigationTitle("search.title")
            .searchable(text: $searchBoxText)
            .onChange(of:searchBoxText) {
                //猫名をcattypeタグに変換
                var text = searchBoxText
                for (key, value) in catNameLocalize {
                    if key.hasPrefix(text) {
                        text = value
                        break
                    }
                }
                searchText = text
            }
        }.onAppear() {
            saveCatnameLocalize()
        }
    }
    //猫名のローカライズを辞書として保持しておく
    func saveCatnameLocalize() {
        let allCatType = 22
        for num in 0 ..< allCatType+1 {
            let key = "cat.name.\(num)"
            let localizeName = NSLocalizedString(key,tableName: "CatNames",bundle: .main,value: key,comment: "")
            catNameLocalize.updateValue(String(num), forKey: localizeName)
        }
    }
}

#Preview {
    SearchView(user: SessionViewModel.previewData,previewImage:.constant(""),previewImageToggle:.constant(false))
}
