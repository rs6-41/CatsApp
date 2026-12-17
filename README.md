# CatsApp - 猫専用SNS

[![iOS 17.4 以上](https://img.shields.io/badge/iOS-17.4%2B-24292F?logo=apple&logoColor=white&labelColor=666666&color=444444)](Client/README.md) [![Swift](https://img.shields.io/badge/Swift-5-0066CC?logo=swift&logoColor=white&labelColor=F05138&color=444444)](Client/CatsApp/Presentation/) [![SwiftUI](https://img.shields.io/badge/SwiftUI-0066CC?logo=swift&logoColor=white&color=007AFF)](Client/CatsApp/Presentation/) [![Java 17](https://img.shields.io/badge/Java-17-B45309?logo=openjdk&logoColor=white&labelColor=ED8B00&color=444444)](Backend/pom.xml) [![MySQL 8.4](https://img.shields.io/badge/MySQL-8.4-4479A1?logo=mysql&logoColor=white&labelColor=00758F&color=444444)](docker/README.md) [![Docker Compose](https://img.shields.io/badge/Docker_Compose-1769AA?logo=docker&logoColor=white&color=1D63ED)](compose.yaml)

CatsApp は、猫の写真を投稿してタイムラインで共有できる iPhone・iPad 向けの SNS です。

## 実装内容

### 生成AI

- 生成AIで投稿文を「猫語」に変換し、タイトルと本文を自動生成
- サーバー経由のChatGPT連携と、AppleのFoundation Modelsを使ったローカル処理

### iOSアプリ

- Appleのヒューマンインターフェイスガイドライン（HIG）に準拠したSwiftUIの画面設計
- Swiftの非同期処理を使ったAPIとのデータ送受信
- アーキテクチャ：MVVMモデルの採用
- アクセシビリティ：VoiceOver、Dynamic Type、コントラスト設定に対応
- ローカライズ：日本語・英語・中国語対応

### バックエンド

- Java Servlet製APIでiOSアプリと通信
- MySQLによるデータ保存
- 投稿画像のリサイズ・圧縮、サーバーへの保存・配信までを実装
- DockerでJavaとSQLの初期構築を自動化

### 技術スタック

| 領域 | 使用技術 |
| --- | --- |
| iOSアプリ | Swift、SwiftUI、UIKit |
| ウィジェット | WidgetKit、App Intents |
| 認証・通知 | Firebase Authentication、Google Sign-In、Firebase Cloud Messaging |
| Web API | Java 17、Servlet、JDBC |
| データベース | MySQL |

## 紹介

**2025年度 進級制作 金賞**

投稿が猫語に変換される新感覚SNS。

抗争や対立から離れ、猫に癒され猫になるプラットフォーム。

フォロワーや拡散を気にせず使える、猫だけが流れる平和な世界。

ようこそ、猫のように気ままなSNSへ。

### モバイルアプリ

Swift製のiOSネイティブアプリとして開発。APIとのデータ送受信/ローカライズ/ウィジェット/通知/アクセシビリティ機能などを実装。

ログイン画面とシングルサインオンはFirebase Authenticationを使用。

AppleのHIG（ヒューマンインターフェイスガイドライン）に準拠したUI/UXをSwiftUIで実装。

### 猫語変換

日本文学「吾輩は猫である」からインスピレーションを受けた、猫の視点で投稿を見ることができる機能です。

生成AIが投稿を猫語に変換します。口調を和らげ、猫目線での会話を楽しめます。

サーバーサイドでOpenAI APIとの通信を行い、ChatGPTによって猫語変換を行なっています。

### バックエンド

Javaで実装し、REST APIとしてアプリと通信。

UbuntuのIaasレンタルサーバー上に、Apache/Java/tomcat/MySQL等を導入。

Dockerによるセットアップの自動化。

### 管理画面

アカウントや投稿をWeb上から管理でき、NGワードも設定できます。

操作画面はJava Servletで作成、ログイン画面はJavaScriptでFirebaseとの通信を実装。

### セキュリティ

安全性を考えた設計を行い、セキュリティ機能も導入しています。

ユーザー情報の暗号化、2段階認証/OAuthの実装、インジェクションを防ぐコード設計、アカウント管理機能。

Let’s EncryptによるSSL暗号化、Cloudflareの導入。

### 言語とアクセシビリティ

誰もが猫を楽しめるSNSを目指しています。

アプリは日本語・英語・中国語に対応。

さらにOSのアクセシビリティ機能が快適に動作するように調整しました。

## ディレクトリ構成

| パス | 内容 |
| --- | --- |
| `Client/CatsApp/Presentation/` | ログイン、タイムライン、投稿、プロフィールなどの画面 |
| `Client/CatsApp/Models/` | ユーザー・投稿・通知・API レスポンスの型 |
| `Client/CatsApp/ViewModels/` | 画面の状態管理、入力チェック、非同期処理の制御 |
| `Client/CatsApp/Services/` | API 通信、認証、画像処理、猫語変換、ウィジェット連携 |
| `Client/dailyCats/` | ホーム画面用ウィジェット |
| `Backend/src/main/java/` | 機能ごとの Servlet |
| [`docker/`](docker/README.md) | DB定義 |
| `docs/` | ドキュメントのリソース |

## APIエンドポイント

| 機能 | パス |
| --- | --- |
| 投稿の取得・作成・削除 | `/API/get_post`、`/API/up_post`、`/API/delete_post` |
| 画像のアップロード | `/API/upload_image` |
| お気に入り | `/API/fav_post` |
| プロフィールの取得・編集 | `/API/get_profile`、`/API/edit_profile` |
| 通知の取得 | `/API/get_notification` |
| 通知用トークン登録 | `POST /API/deviceToken`（フォームの `ssohash` と `deviceToken`） |
| 投稿画像の取得 | `GET /images/{ファイル名}` |
