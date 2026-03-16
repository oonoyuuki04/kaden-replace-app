# API設計書

## 1. 外部API一覧

| # | API | 用途 | MVP | 認証 |
|---|---|---|---|---|
| A1 | 楽天商品検索API | 商品検索・アフィリエイト | ✅ | APIキー |
| A2 | Amazon PA-API 5.0 | 商品検索・アフィリエイト | ✅（売上実績後） | アクセスキー+シークレット |
| A3 | Yahoo!ショッピングAPI v3 | 商品検索・アフィリエイト | v1.1 | アプリケーションID |
| A4 | Firebase Authentication | ユーザー認証 | ✅ | Firebase SDK |
| A5 | Firebase Cloud Firestore | データ保存・同期 | ✅ | Firebase SDK |
| A6 | Firebase Cloud Messaging | プッシュ通知 | v1.1 | Firebase SDK |
| A7 | Firebase Cloud Functions | サーバー処理 | v1.1 | Firebase SDK |
| A8 | Google AdMob | 広告表示 | ✅ | AdMob SDK |
| A9 | RevenueCat | 課金管理 | ✅ | RevenueCat SDK |

---

## 2. 楽天商品検索API（A1）

### 2.1 基本情報
- **エンドポイント：** `https://app.rakuten.co.jp/services/api/IchibaItem/Search/20220601`
- **メソッド：** GET
- **認証：** applicationId（アプリID）
- **レート制限：** 1秒1リクエスト
- **利用料：** 無料
- **登録条件：** 楽天アフィリエイト登録のみ

### 2.2 リクエストパラメータ

| パラメータ | 必須 | 型 | 説明 | 設定値 |
|---|---|---|---|---|
| applicationId | ✅ | string | アプリID | 環境変数から取得 |
| affiliateId | ✅ | string | アフィリエイトID | 環境変数から取得 |
| keyword | ✅ | string | 検索キーワード | 自動生成キーワード |
| sort | - | string | ソート | +itemPrice（価格昇順） |
| hits | - | number | 取得件数 | 10 |
| page | - | number | ページ | 1 |
| availability | - | number | 在庫あり | 1 |
| imageFlag | - | number | 画像あり | 1 |

### 2.3 レスポンスマッピング

```dart
class RakutenProduct {
  final String name;         // Items[].Item.itemName
  final int price;           // Items[].Item.itemPrice
  final String itemUrl;      // Items[].Item.itemUrl（通常URL）
  final String affiliateUrl; // Items[].Item.affiliateUrl（アフィリエイトURL）
  final String imageUrl;     // Items[].Item.mediumImageUrls[0]
  final double rating;       // Items[].Item.reviewAverage
  final int reviewCount;     // Items[].Item.reviewCount
  final bool isAvailable;    // Items[].Item.availability == 1
  final String shopName;     // Items[].Item.shopName
  final int pointRate;       // Items[].Item.pointRate
}
```

### 2.4 エラーハンドリング

| HTTPステータス | 意味 | アプリの処理 |
|---|---|---|
| 200 | 成功 | 正常処理 |
| 400 | パラメータ不正 | キーワード修正して再検索 |
| 404 | 結果なし | 「該当商品が見つかりません」表示 |
| 429 | レート制限超過 | 1秒待機後リトライ（最大3回） |
| 500 | サーバーエラー | キャッシュ表示 or エラー表示 |
| タイムアウト | 10秒超過 | キャッシュ表示 or エラー表示 |

### 2.5 キーワード自動生成ロジック

```dart
String generateSearchKeyword({
  required String categoryId,
  required String makerName,
  String? productName,
  required String searchKeywordTemplate,
}) {
  String keyword = searchKeywordTemplate
      .replaceAll('{maker}', makerName)
      .replaceAll('{model}', productName ?? '');

  // 空白の重複を除去
  keyword = keyword.replaceAll(RegExp(r'\s+'), ' ').trim();

  return keyword;
}

// 互換品検索用キーワード
String generateCompatibleKeyword({
  String? productName,
  required String consumableType,
}) {
  if (productName == null || productName.isEmpty) return '';
  return '$productName 互換 $consumableType';
}
```

### 2.6 アフィリエイトURL動的生成

```dart
String buildRakutenAffiliateUrl(String itemUrl, String affiliateId) {
  // 楽天APIが返すaffiliateUrlをそのまま使用
  // APIレスポンスにaffiliateUrlが含まれるため動的生成不要
  // ただしキャッシュ保存時はitemUrl（通常URL）のみ保存し、
  // 表示時にaffiliateIdを付与して再構築
  return 'https://hb.afl.rakuten.co.jp/hgc/$affiliateId/?pc=$itemUrl';
}
```

---

## 3. Amazon PA-API 5.0（A2）

### 3.1 基本情報
- **エンドポイント：** `https://webservices.amazon.co.jp/paapi5/searchitems`
- **メソッド：** POST
- **認証：** AWS Signature V4（AccessKey + SecretKey）
- **レート制限：** 1リクエスト/秒（TPS）、売上実績に応じて増加
- **利用条件：** Amazon アソシエイト審査通過 + 過去30日間に売上実績

### 3.2 リクエストボディ

```json
{
  "Keywords": "BRITA Maxtra+ 交換フィルター",
  "SearchIndex": "All",
  "ItemCount": 10,
  "PartnerTag": "kaedoki-22",
  "PartnerType": "Associates",
  "Marketplace": "www.amazon.co.jp",
  "Resources": [
    "Images.Primary.Medium",
    "ItemInfo.Title",
    "Offers.Listings.Price",
    "Offers.Listings.Availability.Type",
    "CustomerReviews.StarRating",
    "CustomerReviews.Count"
  ]
}
```

### 3.3 レスポンスマッピング

```dart
class AmazonProduct {
  final String asin;         // SearchResult.Items[].ASIN
  final String name;         // SearchResult.Items[].ItemInfo.Title.DisplayValue
  final int price;           // SearchResult.Items[].Offers.Listings[0].Price.Amount
  final String detailUrl;    // SearchResult.Items[].DetailPageURL
  final String imageUrl;     // SearchResult.Items[].Images.Primary.Medium.URL
  final double rating;       // SearchResult.Items[].CustomerReviews.StarRating.Value
  final int reviewCount;     // SearchResult.Items[].CustomerReviews.Count
  final bool isAvailable;    // Offers.Listings[0].Availability.Type == "Now"
}
```

### 3.4 PA-API利用不可時のフォールバック

```
PA-API利用可能チェック:
  1. アソシエイト審査通過済み？ → No → 楽天のみ表示
  2. 過去30日の売上実績あり？ → No → 楽天のみ表示
  3. APIキー設定済み？ → No → 楽天のみ表示
  4. すべてYes → Amazon検索実行

MVP初期は楽天APIのみで動作し、
Amazon売上実績ができ次第PA-APIを有効化する。
```

### 3.5 アフィリエイトURL動的生成

```dart
String buildAmazonAffiliateUrl(String asin, String partnerTag) {
  return 'https://www.amazon.co.jp/dp/$asin?tag=$partnerTag';
}
```

---

## 4. Yahoo!ショッピングAPI v3（A3）

### 4.1 基本情報
- **エンドポイント：** `https://shopping.yahooapis.jp/ShoppingWebService/V3/itemSearch`
- **メソッド：** GET
- **認証：** appid（アプリケーションID）
- **レート制限：** 制限は緩い（公式では明示なし）
- **アフィリエイト：** バリューコマース経由

### 4.2 リクエストパラメータ

| パラメータ | 必須 | 型 | 説明 | 設定値 |
|---|---|---|---|---|
| appid | ✅ | string | アプリID | 環境変数から取得 |
| query | ✅ | string | 検索キーワード | 自動生成キーワード |
| results | - | number | 取得件数 | 10 |
| sort | - | string | ソート | +price（価格昇順） |
| in_stock | - | boolean | 在庫あり | true |
| image_size | - | number | 画像サイズ | 300 |

### 4.3 アフィリエイトURL動的生成

```dart
String buildYahooAffiliateUrl(String itemUrl, String sid, String pid) {
  final encodedUrl = Uri.encodeComponent(itemUrl);
  return 'https://ck.jp.ap.valuecommerce.com/servlet/referral?sid=$sid&pid=$pid&vc_url=$encodedUrl';
}
```

---

## 5. Cloud Functions（A7）

### 5.1 関数一覧

| 関数名 | トリガー | 用途 | フェーズ |
|---|---|---|---|
| onUserDelete | Auth onDelete | ユーザーデータ完全削除 | MVP |
| addMaker | HTTPS Callable | メーカー追加（スパム防止） | MVP |
| searchProducts | HTTPS Callable | 商品検索プロキシ（APIキー秘匿） | MVP |
| batchPriceCheck | Cloud Scheduler | 日次価格チェック | v1.1 |
| batchSaleDetect | Cloud Scheduler | セール検知・通知 | v1.1 |
| aggregateData | Firestore onWrite | 集合知データ集約 | v1.1 |
| cleanupPriceHistory | Cloud Scheduler | 180日超の価格履歴削除 | v1.1 |

### 5.2 onUserDelete

```typescript
// ユーザー削除時にFirestoreの関連データを完全削除
export const onUserDelete = functions.auth.user().onDelete(async (user) => {
  const uid = user.uid;

  // バッチ削除
  const batch = admin.firestore().batch();

  // items サブコレクション削除
  const items = await admin.firestore()
    .collection('users').doc(uid)
    .collection('items').get();

  for (const item of items.docs) {
    // history サブコレクション削除
    const histories = await item.ref.collection('history').get();
    histories.docs.forEach(h => batch.delete(h.ref));
    batch.delete(item.ref);
  }

  // settings サブコレクション削除
  const settings = await admin.firestore()
    .collection('users').doc(uid)
    .collection('settings').get();
  settings.docs.forEach(s => batch.delete(s.ref));

  // ユーザードキュメント削除
  batch.delete(admin.firestore().collection('users').doc(uid));

  // 家族グループからの離脱
  // （省略：familyIdがある場合はmembersから削除）

  await batch.commit();
});
```

### 5.3 addMaker

```typescript
// メーカー追加（レート制限 + バリデーション付き）
export const addMaker = functions.https.onCall(async (data, context) => {
  // 認証チェック
  if (!context.auth) throw new HttpsError('unauthenticated', '認証が必要です');

  // レート制限（1ユーザーにつき1日5件まで）
  const recentAdds = await admin.firestore()
    .collection('makerRequests')
    .where('uid', '==', context.auth.uid)
    .where('createdAt', '>', new Date(Date.now() - 86400000))
    .get();

  if (recentAdds.size >= 5) {
    throw new HttpsError('resource-exhausted', '1日のメーカー追加上限に達しました');
  }

  // バリデーション
  const name = data.name?.trim();
  if (!name || name.length < 1 || name.length > 50) {
    throw new HttpsError('invalid-argument', 'メーカー名が不正です');
  }

  // 重複チェック
  const existing = await admin.firestore()
    .collection('makers')
    .where('name', '==', name)
    .get();

  if (!existing.empty) {
    return { makerId: existing.docs[0].id, existed: true };
  }

  // 追加
  const ref = await admin.firestore().collection('makers').add({
    name,
    nameKana: data.nameKana || '',
    relatedCategories: data.relatedCategories || [],
    isVerified: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { makerId: ref.id, existed: false };
});
```

### 5.4 searchProducts

```typescript
// 商品検索プロキシ（APIキーをクライアントに露出させない）
// レート制限: 1ユーザーにつき1分5リクエストまで
export const searchProducts = functions.https.onCall(async (data, context) => {
  if (!context.auth) throw new HttpsError('unauthenticated', '認証が必要です');

  // レート制限チェック
  const uid = context.auth.uid;
  const rateLimitRef = admin.firestore().collection('rateLimits').doc(uid);
  const rateLimitDoc = await rateLimitRef.get();
  const now = Date.now();
  const oneMinuteAgo = now - 60000;

  if (rateLimitDoc.exists) {
    const timestamps: number[] = rateLimitDoc.data()?.searchTimestamps || [];
    const recentRequests = timestamps.filter(t => t > oneMinuteAgo);
    if (recentRequests.length >= 5) {
      throw new HttpsError('resource-exhausted', 'リクエスト制限に達しました。1分後に再試行してください');
    }
    await rateLimitRef.update({
      searchTimestamps: [...recentRequests, now],
    });
  } else {
    await rateLimitRef.set({ searchTimestamps: [now] });
  }

  const keyword = data.keyword?.trim();
  if (!keyword) throw new HttpsError('invalid-argument', 'キーワードが必要です');

  // ローカルキャッシュ用のデータを返す（アフィリエイトIDなし）
  const results = {
    rakuten: await searchRakuten(keyword),
    amazon: await searchAmazon(keyword), // PA-API利用可能な場合のみ
    yahoo: await searchYahoo(keyword),
  };

  return results;
});
```

### 5.5 batchPriceCheck（v1.1）

```typescript
// 毎日3:00 JSTに実行
// バッチ価格チェック - 分割実行設計
// Cloud Functionsのタイムアウト（9分）を超えないよう、
// キーワードをチャンクに分割して複数回実行する。
//
// 分割戦略:
//   1. 全ユーザーのアイテムからユニークキーワードを抽出
//   2. 500キーワードごとにチャンク分割
//   3. 各チャンクを個別のCloud Taskとしてキューに投入
//   4. 各タスクは5〜8分以内に完了（500件 × 1秒/件 ≒ 8分）
//
// スケール見積もり:
//   DAU 1,500  → 約300ユニークキーワード → 1チャンク（9分以内）
//   DAU 10,000 → 約2,000キーワード → 4チャンク（並列実行で約9分）
//   DAU 50,000 → 約8,000キーワード → 16チャンク（並列実行で約9分）

// メインスケジューラ: キーワード収集 + チャンク分割 + タスク投入
export const batchPriceCheck = functions.pubsub
  .schedule('0 18 * * *') // UTC 18:00 = JST 3:00
  .timeZone('Asia/Tokyo')
  .onRun(async () => {
    // 1. 全ユーザーのアイテムからユニークな検索キーワードを抽出
    // 2. 500件ごとにチャンク分割
    // 3. 各チャンクをCloud Tasksキューに投入
  });

// チャンク処理: 個別のキーワード群を処理
export const processPriceCheckChunk = functions.https.onRequest(async (req, res) => {
  const keywords: string[] = req.body.keywords;
  // 各キーワードでAPI検索（1秒間隔）
  // 価格履歴に記録
  // 前回価格と比較してセール検知
  // セール検知時はプレミアムユーザーに通知
  res.status(200).send('OK');
});
```

---

## 6. APIキー管理

### 6.1 保存場所

| 環境 | 保存先 | 備考 |
|---|---|---|
| 開発 | .env ファイル（.gitignore対象） | ローカル開発用 |
| Cloud Functions | Firebase Secret Manager | サーバーサイドAPIキー |
| アプリ内 | Firebase Remote Config | AdMob等のクライアントサイドキー |

### 6.2 管理するキー一覧

| キー名 | 用途 | 保存先 |
|---|---|---|
| RAKUTEN_APP_ID | 楽天API アプリID | Secret Manager |
| RAKUTEN_AFFILIATE_ID | 楽天アフィリエイトID | アプリ内（動的付与用） |
| AMAZON_ACCESS_KEY | Amazon PA-API アクセスキー | Secret Manager |
| AMAZON_SECRET_KEY | Amazon PA-API シークレットキー | Secret Manager |
| AMAZON_PARTNER_TAG | Amazon アソシエイトタグ | アプリ内（動的付与用） |
| YAHOO_APP_ID | Yahoo! アプリID | Secret Manager |
| VC_SID | バリューコマース SID | アプリ内（動的付与用） |
| VC_PID | バリューコマース PID | アプリ内（動的付与用） |
| ADMOB_APP_ID_ANDROID | AdMob アプリID（Android） | AndroidManifest.xml |
| ADMOB_APP_ID_IOS | AdMob アプリID（iOS） | Info.plist |
| REVENUECAT_API_KEY | RevenueCat APIキー | アプリ内 |

### 6.3 セキュリティ方針

- 商品検索APIの呼び出しはCloud Functions経由（APIキーをクライアントに露出させない）
- アフィリエイトIDのみクライアント側で保持（URL動的生成に必要）
- アフィリエイトIDは難読化して保持（完全な秘匿は不可能だが抑止効果あり）
- Firebase App Checkを有効化し、不正なAPIコールを防止

---

## 7. API呼び出しフロー

```
ユーザーがアイテム登録 or 詳細画面を開く
    ↓
ローカルキャッシュ（Hive）チェック
    ↓
┌─ キャッシュあり（24時間以内）──→ キャッシュデータ表示
│
└─ キャッシュなし or 期限切れ
    ↓
Cloud Functions: searchProducts 呼び出し
    ↓
┌─ Cloud Functions内 ─────────────────┐
│  1. 楽天API検索（必須）              │
│  2. Amazon PA-API検索（可能な場合）   │
│  3. Yahoo!API検索（v1.1以降）        │
│  4. 結果を統合して返却                │
│     ※アフィリエイトURLは含めない      │
└──────────────────┬──────────────────┘
                   ↓
クライアント側でアフィリエイトID付与してURL生成
    ↓
ローカルキャッシュ（Hive）に保存
    ↓
画面に表示（PR表示付き）
    ↓
ユーザーが商品タップ
    ↓
アフィリエイトURL付きで外部ブラウザ起動
    ↓
クリックログをFirestoreに記録
```
