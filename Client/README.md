<img width="200" src="https://raw.githubusercontent.com/catsapp-rs/catsapp-rs/refs/heads/main/logo.png" />
<h2><b>iOS Client</b></h2>
CatsApp's iOS client. It is made with SwiftUI.

iPhone and iPad is supported as a native app on iOS 17.4 or later.

[Testflight](https://testflight.apple.com/join/q3my4UWs)

![Swift](https://custom-icon-badges.herokuapp.com/badge/Swift-F05138.svg?logo=Swift&logoColor=white)
![Swift5.1](https://img.shields.io/badge/Swift-5.1-orange)
![iOS17.4](https://img.shields.io/badge/iOS-17.4-blue)

## iOS アーキテクチャ

SwiftUI の画面を MVVM + Service で構成しています。

| 層 | 主な役割 | 投稿時の例 |
| --- | --- | --- |
| [Presentation](CatsApp/Presentation/) | 入力、表示、画面遷移 | UploadView がフォームと送信結果を表示 |
| [ViewModels](CatsApp/ViewModels/) | 画面状態、入力検証、処理の順序 | UploadViewModel が画像送信・猫語変換・投稿を制御 |
| [Services](CatsApp/Services/) | 通信や SDK の呼び出し | ImageService、AIService、PostService が各処理を実行 |
| [Models](CatsApp/Models/) | データの型 | UPPost が送信内容、Post が取得した投稿を表現 |

アプリ全体のユーザー情報と接続先は SessionViewModel が管理します。画面固有の ViewModel は SwiftUI の `@State` で保持し、シートの表示やナビゲーションなどの UI 状態は View に残します。

### テスト

Xcode で `CatsApp-dev` スキームと iOS シミュレータを選び、Test Navigator から `CatsAppTests` を実行します。[ViewModelTests.swift](CatsAppTests/ViewModelTests.swift) では投稿取得をテスト用の実装に差し替え、検索結果の競合やオフライン時の動作を検証します。
