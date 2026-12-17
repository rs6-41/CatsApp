# データベース

## ER図
```mermaid
erDiagram
    user ||--o{ post : 投稿
    user ||--o| userDB : ブックマーク・フォロー
    user ||--o{ notification : 通知受信
    post ||--o{ notification : 通知対象

    user {
        int uid PK
        string ssohash UK
        string id UK
        json deviceToken
        string displayname
        string profile
    }

    post {
        string postID PK
        string id
        string title
        string description
        json imageURL
        json favorite
        datetime date
    }

    userDB {
        string ssohash512 PK
        json bookmark
        json follow
        json tag
    }

    notification {
        int uid PK
        string id
        string postid
        string sender
        boolean readed
    }

    status {
        int singleton PK
        boolean status
        string uuid
    }
```

## テーブル

| テーブル | 用途 | 主キー | 一意制約（主キー以外） |
| --- | --- | --- | --- |
| [post](#post) | 投稿・画像・いいね | `postID` | なし |
| [user](#user) | アカウントとプロフィール | `uid` | `ssohash`、`id` |
| [userDB](#userdb) | ブックマークとフォロー | `ssohash512` | なし |
| [status](#status) | サーバー状態通知のローカライズ | `singleton` | なし |
| [notification](#notification) | いいね通知 | `uid` | なし |
| [catmatch](#catmatch) | マッチング（廃止） | なし | なし |

### post

| カラム | 型 | NULLを許可 | 既定値 | 用途 |
| --- | --- | --- | --- | --- |
| `id` | `CHAR(16)` | いいえ | — | 投稿者のアカウントID（user.id） |
| `postID` | `CHAR(36)` | いいえ | — | 投稿ID |
| `title` | `TEXT` | いいえ | — | タイトル |
| `description` | `TEXT` | いいえ | — | 本文 |
| `imageURL` | `JSON` | いいえ | — | 画像URLの一覧 |
| `date` | `DATETIME` | いいえ | — | 投稿日時 |
| `favorite` | `JSON` | いいえ | — | いいねしたユーザーの一覧 |
| `hidden` | `TINYINT(1)` | いいえ | `0` | 非表示フラグ |
| `cattype` | `INT` | いいえ | — | 猫の種類 |
| `ai` | `TINYINT(1)` | いいえ | `0` | AI生成フラグ |
| `delkey` | `TEXT` | いいえ | — | 投稿削除キー |

### user

| カラム | 型 | NULLを許可 | 既定値 | 用途 |
| --- | --- | --- | --- | --- |
| `uid` | `INT` | いいえ | AUTO_INCREMENT | 内部ユーザー ID |
| `ssohash` | `CHAR(255)` | いいえ | — | Firebase UID のハッシュ値 |
| `id` | `CHAR(16)` | いいえ | — | アカウント ID |
| `deviceToken` | `JSON` | はい | `NULL` | FCM トークンの文字列配列 |
| `displayname` | `VARCHAR(25)` | はい | `Unknown` | 表示名 |
| `icon` | `TEXT` | はい | `NULL` | アイコン画像の URL |
| `verification` | `TINYINT(1)` | いいえ | `0` | 公式・認証済みフラグ |
| `hidden` | `TINYINT(1)` | いいえ | `0` | 凍結・非表示フラグ |
| `profile` | `VARCHAR(512)` | はい | `NULL` | プロフィール文 |

### userDB

| カラム | 型 | NULLを許可 | 既定値 | 用途 |
| --- | --- | --- | --- | --- |
| `ssohash512` | `VARCHAR(512)` | いいえ | — | SSO の UID の SHA-512 ハッシュ値 |
| `bookmark` | `JSON` | はい | `NULL` | ブックマークした投稿 ID（post.postID）の一覧 |
| `follow` | `JSON` | はい | `NULL` | フォロー中のユーザー一覧 |
| `tag` | `JSON` | はい | `NULL` | フォロー中のタグ一覧 |

### status

| カラム | 型 | NULLを許可 | 既定値 | 用途 |
| --- | --- | --- | --- | --- |
| `singleton` | `TINYINT` | いいえ | `1` | 1 に固定。状態は既存行を UPDATE する |
| `status` | `TINYINT(1)` | いいえ | — | 稼働状態（1＝稼働中、0＝停止中） |
| `uuid` | `TEXT` | いいえ | — | 状態通知の識別子 |
| `message_ja` | `TEXT` | はい | `NULL` | 日本語 |
| `message_en` | `TEXT` | はい | `NULL` | 英語 |
| `message_cs` | `TEXT` | はい | `NULL` | 簡体字中国語 |
| `message_ct` | `TEXT` | はい | `NULL` | 繁体字中国語 |

### notification

| カラム | 型 | NULLを許可 | 既定値 | 用途 |
| --- | --- | --- | --- | --- |
| `uid` | `INT` | いいえ | AUTO_INCREMENT | 通知ID |
| `id` | `CHAR(16)` | いいえ | — | 投稿者のID |
| `type` | `VARCHAR(32)` | いいえ | — | 通知種別（fav） |
| `postid` | `CHAR(36)` | いいえ | — | 投稿ID |
| `sender` | `CHAR(16)` | いいえ | — | いいねしたユーザーのID |
| `readed` | `TINYINT(1)` | いいえ | `0` | 既読フラグ |

### catmatch（廃止）

| カラム | 型 | NULLを許可 | 既定値 | 用途 |
| --- | --- | --- | --- | --- |
| `id` | `TEXT` | いいえ | — | アカウント ID（user.id） |
| `name` | `VARCHAR(25)` | いいえ | — | ユーザーの表示名 |
| `gen` | `INT` | いいえ | `2` | 性別（0＝M、1＝F、2＝X／その他） |
| `age` | `INT` | はい | `NULL` | 年齢 |
| `castration` | `TINYINT(1)` | いいえ | — | 去勢の有無 |
| `profile` | `TEXT` | いいえ | — | プロフィール文 |
| `country` | `VARCHAR(2)` | いいえ | — | 国・地域コード |
| `area` | `TEXT` | はい | `NULL` | 国内のエリア |