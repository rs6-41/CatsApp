import WidgetKit
import SwiftUI

// MARK: ウィジェットデータ定義
//データを取って変数に格納（仮にプレースホルダを入れている）
var widgetDatas:[CatsWidgetData] = [PlaceholderData()]
//ウィジェットデータ構造体
struct CatsWidgetData: Identifiable {
    var id: String?
    var displayName: String
    var postID:String?
    var image:UIImage
    var verification:Bool
}

struct CatsWidget: TimelineEntry {
    var date: Date
    var configuration: dailyCatsIntent
    var datas:[CatsWidgetData]
}

//プレースホルダ
func PlaceholderData() -> CatsWidgetData {
    let id:String = "catsapp"
    let displayName:String = "CatsApp"
    let postID:String? = nil
    let image = UIImage(named:"placeholder")!
    let verification:Bool = true
    return CatsWidgetData(id: id, displayName: displayName, postID: postID, image: image, verification: verification)
}


//---------------
//MARK: ウィジェット本体
struct Provider: AppIntentTimelineProvider {
    //準備中
    func placeholder(in context: Context) -> CatsWidget {
        CatsWidget(date: Date(), configuration: dailyCatsIntent(),datas:[PlaceholderData()])
    }

    //プレビュー
    func snapshot(for configuration: dailyCatsIntent, in context: Context) async -> CatsWidget {
        CatsWidget(date: Date(), configuration: dailyCatsIntent(),datas:[PlaceholderData()])
    }
    
    //タイムライン
    func timeline(for configuration: dailyCatsIntent, in context: Context) async -> Timeline<CatsWidget> {
        var entries: [CatsWidget] = []
        let currentDate = Date()
        
        if let datas = getWidgetData() {
            widgetDatas = datas
            widgetDatas = Array(widgetDatas.prefix(5))
        }
        
        for hourOffset in 0 ..< 6 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = CatsWidget(date: entryDate, configuration: dailyCatsIntent(),datas:widgetDatas)
            entries.append(entry)
        }

        return Timeline(entries: entries, policy: .atEnd)
    }
}

//---------------
//MARK: ウィジェットのGUI

//ホーム画面の動的な画像表示
struct dailyCats: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "dailyCats", intent: dailyCatsIntent.self, provider: Provider()) { entry in
            let widgetData = entry.datas.randomElement() ?? PlaceholderData()
            dailyCatsWidgetView(entry: entry,widgetData:widgetData)
                .containerBackground(for: .widget) {
                    Image(uiImage: widgetData.image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                }
        }
        .configurationDisplayName("widget.dailyCats.title")
        .description("widget.dailyCats.description")
        .supportedFamilies([.systemSmall, .systemMedium,. systemLarge,.systemExtraLarge])
    }
}
struct dailyCatsWidgetView : View {
    var entry: Provider.Entry
    let widgetData:CatsWidgetData
    let placeholderData = PlaceholderData()
    var body: some View {
        HStack {
            VStack(alignment:.leading,spacing:3) {
                HStack(alignment:.center, spacing:2) {
                    Text(widgetData.displayName)
                        .bold()
                        .lineLimit(1)
                        .foregroundStyle(.white)
                        .shadow(radius: 3)
                    if widgetData.verification {
                        Image(systemName:"checkmark.seal.fill")
                            .foregroundStyle(.white)
                            .font(.callout)
                    }
                }
                Text("@\(widgetData.id!)")
                    .foregroundStyle(Color(red: 0.75, green: 0.75, blue: 0.75))
                    .lineLimit(1)
                    .font(.subheadline)
                    .shadow(color: Color.white.opacity(0.5), radius: 3)
                Spacer()
                
            }.padding(5)
            Spacer()
        }
    }
}

//MARK: ウィジェットデータの取得
struct CatsWidgetJSONData: Identifiable, Codable {
    var id: String
    var displayName: String
    var postID:String
    var image:String
    var verification:Bool
}

func loadImage(name: String) -> UIImage? {
    let fm = FileManager.default
    guard let url = fm.containerURL(forSecurityApplicationGroupIdentifier: "group.com.catsapp")?
        .appendingPathComponent(name),
          let data = try? Data(contentsOf: url) else {
        return nil
    }
    return UIImage(data: data)
}

func getWidgetData() -> [CatsWidgetData]? {
    let fm = FileManager.default
    let url = fm.containerURL(forSecurityApplicationGroupIdentifier: "group.com.catsapp")!
        .appendingPathComponent("widget.json")

    guard let data = try? Data(contentsOf: url),
          let cats = try? JSONDecoder().decode([CatsWidgetJSONData].self, from: data) else {
        return nil
    }
    
    var widgetData:[CatsWidgetData] = []
    for cat in cats {
        let image = loadImage(name:cat.image)!
        widgetData.append(CatsWidgetData(id:cat.id,displayName: cat.displayName,postID:cat.postID,image:image,verification: cat.verification))
    }

    return widgetData
}

//MARK: プレビュー
#Preview(as: .systemSmall) {
    dailyCats()
} timeline: {
    CatsWidget(date: Date(), configuration: .noai,datas:[PlaceholderData()])
}

extension dailyCatsIntent {
    fileprivate static var noai: dailyCatsIntent {
        let intent = dailyCatsIntent()
        intent.ai = false
        return intent
    }
}
