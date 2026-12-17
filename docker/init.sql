SET NAMES utf8mb4;

-- 投稿情報
CREATE TABLE `post` (
  `id` char(16) NOT NULL COMMENT 'アカウント識別ID(User参照)',
  `postID` char(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '投稿識別',
  `title` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'タイトル',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '本文',
  `imageURL` json NOT NULL COMMENT '画像',
  `date` datetime NOT NULL COMMENT '投稿日時',
  `favorite` json NOT NULL COMMENT 'いいねしたユーザー',
  `hidden` tinyint(1) NOT NULL DEFAULT 0 COMMENT '非表示',
  `cattype` int NOT NULL COMMENT '猫の種類',
  `ai` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'AI生成されたコンテンツ',
  `delkey` text NOT NULL,
  PRIMARY KEY (`postID`),
  KEY `idx_post_user_date` (`id`, `date`),
  KEY `idx_post_date` (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='投稿情報';

-- ユーザー情報
CREATE TABLE `user` (
  `uid` int NOT NULL AUTO_INCREMENT,
  `ssohash` char(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'FirebaseのUIDのハッシュ値',
  `id` char(16) NOT NULL,
  `deviceToken` json DEFAULT NULL COMMENT 'FCMトークンの配列',
  `displayname` varchar(25) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'Unknown' COMMENT '表示名',
  `icon` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT 'アイコンのURL',
  `verification` tinyint(1) NOT NULL DEFAULT 0 COMMENT '公式/認証',
  `hidden` tinyint(1) NOT NULL DEFAULT 0 COMMENT '凍結(非表示)',
  `profile` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT 'プロフィール文章',
  PRIMARY KEY (`uid`),
  UNIQUE KEY `ssohash` (`ssohash`),
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='ユーザー情報';

-- ユーザーの操作
CREATE TABLE `userDB` (
  `ssohash512` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'SSOのUIDのSHA-512ハッシュ値',
  `bookmark` json DEFAULT NULL COMMENT 'ブックマークした投稿ID(Post参照)の投稿一覧',
  `follow` json DEFAULT NULL COMMENT 'フォローしているユーザー(User参照)一覧',
  `tag` json DEFAULT NULL COMMENT 'フォローしているタグ',
  PRIMARY KEY (`ssohash512`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='ユーザーの操作';

-- サーバー状態通知のローカライズ
CREATE TABLE `status` (
  `singleton` tinyint NOT NULL DEFAULT 1 PRIMARY KEY CHECK (singleton = 1),
  `status` tinyint(1) NOT NULL,
  `uuid` text NOT NULL COMMENT '毎回UUIDを生成',
  `message_ja` text COMMENT '日本語',
  `message_en` text COMMENT 'English',
  `message_cs` text COMMENT '中文(简)',
  `message_ct` text COMMENT '中文(繁)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='サーバー状態通知のローカライズ';

-- マッチング（廃止）
CREATE TABLE `catmatch` (
  `id` text NOT NULL COMMENT 'アカウント識別ID(User参照)',
  `name` varchar(25) NOT NULL COMMENT 'ユーザーの表示名',
  `gen` int NOT NULL DEFAULT '2' COMMENT '性別(0=M,1=F,2=X/Other)',
  `age` int DEFAULT NULL COMMENT '年齢',
  `castration` tinyint(1) NOT NULL COMMENT '去勢',
  `profile` text NOT NULL COMMENT 'プロフィール文章',
  `country` varchar(2) NOT NULL COMMENT '国と地域',
  `area` text COMMENT '国家内のエリア'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='マッチング（廃止）';

-- 通知
CREATE TABLE `notification` (
  `uid` int NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `id` char(16) NOT NULL COMMENT '通知先',
  `type` varchar(32) NOT NULL,
  `postid` char(36) NOT NULL,
  `sender` char(16) NOT NULL,
  `readed` tinyint(1) NOT NULL DEFAULT 0,
  KEY `idx_notification_user` (`id`, `uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='通知';

-- APIの初期状態を稼働中にする。
INSERT INTO `status` (`status`, `uuid`) VALUES (1, UUID());
