import WidgetKit
import UIKit

struct WidgetService {
    func update(post: Post?, userInfo: User) async {
        guard
            let urls = post?.imageURL,
            urls.isEmpty == false,
            userInfo.verification == true
        else { return }

        // ランダム画像URLを確定
        guard
            let randomURLString = urls.randomElement(),
            let url = URL(string: randomURLString),
            let image = try? await ImageService().download(url)
        else { return }

        let fileName = UUID().uuidString

        // AppGroup に画像保存
        saveImageToAppGroup(image, name: fileName)

        // 新しいデータを作成
        let newData = CatsWidgetData(
            id: userInfo.id,
            displayName: userInfo.displayname,
            postID: post?.postID,
            image: fileName,
            verification: userInfo.verification ?? false
        )

        // JSON 配列として保存する
        let fm = FileManager.default
        guard let containerURL = fm.containerURL(forSecurityApplicationGroupIdentifier: "group.com.catsapp")?
            .appendingPathComponent("widget.json") else { return }

        var currentData: [CatsWidgetData] = []

        if let data = try? Data(contentsOf: containerURL),
           let decoded = try? JSONDecoder().decode([CatsWidgetData].self, from: data) {
            currentData = decoded
        }

        // 重複投稿を排除
        currentData.removeAll { $0.postID == newData.postID }

        // 最新データを先頭に追加
        currentData.insert(newData, at: 0)

        // 保存
        if let encoded = try? JSONEncoder().encode(currentData) {
            try? encoded.write(to: containerURL)
        }

        // ウィジェットを更新
        WidgetCenter.shared.reloadTimelines(ofKind: "dailyCats")
    }

    private func saveImageToAppGroup(_ image: UIImage, name: String) {
        let fm = FileManager.default
        if let url = fm.containerURL(forSecurityApplicationGroupIdentifier: "group.com.catsapp")?
            .appendingPathComponent(name),
           let data = image.pngData() {
            try? data.write(to: url)
        }
    }

}
