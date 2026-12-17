import SwiftUI

//Preview用のダミーデータ
let previewURL = Bundle.main.url(forResource: "test", withExtension: "jpg")?.absoluteString ?? noImage

var PreviewProfile:Profile = Profile(
    id: "test",
    displayname: "Test User",
    icon: previewURL,
    verification: true,
    hidden: false,
    profile:"テストテストテストテストテスト"
)
var preview_lang = "ja" //ja, en, zh_CN

extension SessionViewModel {
    static var previewData: SessionViewModel {
        let data = SessionViewModel()
        data.userIdentifier = "test"
        data.server = "https://cat.rs6apps.com/API"
        data.userInfo = User(
            id: "test",
            ssohash: "f0a614fcd9d34990ed5b7eb23af6d0f80e4263c94b9edf8e841ff4800cc7cd64",
            deviceToken: [],
            displayname: "Test User",
            icon: previewURL,
            verification: true,
            hidden: false,
            profile:"これはテスト用のプロフィールです"
        )
        data.posts = [
            Post(
                id: "1",
                postID: UUID().uuidString,
                title: "Test",
                catpunsTitle: "Meow",
                description: "これはテスト用の投稿です",
                catpuns:"meow meow Test",
                imageURL: [
                    previewURL,
                    previewURL
                ],
                date: "2000-01-01 12:59:59",
                favorite: ["test2"],
                hidden: false,
                cattype: 1,
                ai: false
            ),
            Post(
                id: "2",
                postID: UUID().uuidString,
                title: "Test2",
                catpunsTitle: "Meow 2",
                description: "This is test post.",
                catpuns: "meow meow meow",
                imageURL: [
                    previewURL,
                    previewURL,
                    previewURL
                ],
                date: "1970-01-02 00:00:00",
                favorite: ["test3"],
                hidden: true,
                cattype: 2,
                ai: true
            ),
            Post(
                id: "3",
                postID: UUID().uuidString,
                title: "Test3",
                catpunsTitle: "Meow 2",
                description: "This is test post.",
                catpuns: "meow meow meow",
                imageURL: [
                    previewURL
                ],
                date: "1970-01-02 00:00:00",
                favorite: ["test3"],
                hidden: true,
                cattype: 3,
                ai: true
            ),
            Post(
                id: "4",
                postID: UUID().uuidString,
                title: "Test4",
                catpunsTitle: "Meow 2",
                description: "This is test post.",
                catpuns: "meow meow meow",
                imageURL: [
                    previewURL,
                    previewURL,
                    previewURL,
                    previewURL
                ],
                date: "3000-10-31 00:00:00",
                favorite: ["test3"],
                hidden: true,
                cattype: 20,
                ai: true
            )
        ]
        return data
    }
}
