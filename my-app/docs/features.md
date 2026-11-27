# 機能: 書誌情報の取得・登録・バーコードスキャン

## 書誌情報の取得

### 処理（`lookup/BibliographicLookup.kt`）

`suspend fun lookup(isbn13: String): LookupOutcome`。`LookupOutcome` は次の 3 つ（`sealed interface`）:

| 値 | いつ |
|---|---|
| `Found(result: LookupResult)` | どこかで書名が取れた |
| `NotFound` | 少なくとも 1 つの取得元が「該当なし」と答え、どこでも書名が取れなかった |
| `Unavailable` | すべての取得元が失敗した（通信できない・タイムアウト・429・5xx・解析失敗） |

`LookupResult`（`data class`）: `isbn13` `title` `volume` `authors` `publisher` `publishedOn` `source`（`MetadataSource`）`coverUrl`。
`Book` と同じ `displayTitle` を持つ。

1. 国立国会図書館サーチ → Google Books の順に問い合わせ、**書名が取れた最初の結果**を採る
2. 表紙（`coverUrl`）は Google Books の `imageLinks.thumbnail` だけを使う。NDL で書名が取れたときも Google Books に
   問い合わせて表紙だけを採る（Google が失敗・該当なしなら表紙なしで NDL の結果を返す）。
   NDL の表紙 URL（`/thumbnail/<isbn13>.jpg`）は CloudFront が 403 を返すため使わない。

| 取得元 | クラス（`lookup/`） | リクエスト | 取り出す値 |
|---|---|---|---|
| 国立国会図書館サーチ | `NdlSearchClient` | `GET https://ndlsearch.ndl.go.jp/api/opensearch?isbn=<isbn13>`（RSS / XML） | 最初の `item` の `dc:title` / `dcndl:volume`（巻数）/ `dc:creator`（正規化して重複を除き、`、` で連結）/ `dc:publisher` / `dcterms:issued` |
| Google Books | `GoogleBooksClient` | `GET https://www.googleapis.com/books/v1/volumes?q=isbn:<isbn13>`（キーがあれば `&key=`） | `items[0].volumeInfo` の `title`（`subtitle` があれば全角空白で連結）/ `authors` / `publisher` / `publishedDate` / `imageLinks.thumbnail`（`http:` は `https:` にする）。巻数は取らない（`null`） |

- 各クライアントは `OkHttpClient` と接続先のベース URL（`HttpUrl`）をコンストラクタで受け取る（テストで MockWebServer に向けるため）。
  戻り値は「見つかった値 / 該当なし / 失敗」を区別できる形にする。
- HTTP は OkHttp（`AppContainer` の 1 つを共有）。接続・読み取りのタイムアウトは各 3 秒。ヘッダーに `User-Agent: ShelfScan` を付ける。
  通信は `Dispatchers.IO` で行う。429 は 1 秒待って 1 回だけ再試行する（待ちはテストで差し替えられるようにする）。
  失敗は `Log.w`（タグ `ShelfScan`）を出して「その取得元では失敗」として次へ進む。
- JSON は kotlinx.serialization（`ignoreUnknownKeys = true`）。XML は `XmlPullParser`（名前空間を有効にし、要素は名前空間 URI とローカル名で引く）。
- 出版日は `YYYY` / `YYYY-MM` / `YYYY-MM-DD` に正規化できたものだけ入れる（できなければ `null`）。
  NDL は `2003.6` のように `.` 区切り・月が 1 桁で返るため、`-` 区切り・2 桁に直す（`2003-06`）。
- NDL の `dc:creator` は目録形式（`永野, 護, 1960-`）で、同じ人が `夏目, 漱石` と `夏目 漱石` のように重複して返る。
  `NdlSearchClient.normalizeCreator` で `,` で分け、年だけの部分（`^[\d?-]+$`）を捨てて半角スペースでつなぐ（`永野 護`）。
- Google Books の API キー（`BuildConfig.GOOGLE_BOOKS_API_KEY`。空なら付けない）を付けるときは、
  `X-Android-Package`（`context.packageName`）と `X-Android-Cert`（署名証明書の SHA-1。大文字の 16 進・区切りなし）を付ける。
  証明書は `PackageManager.getPackageInfo(…, GET_SIGNING_CERTIFICATES)`（API 28 未満は `GET_SIGNATURES`）から求める（`lookup/AndroidKeyHeaders.kt`）。

### 登録（`lookup/BookRegistration.kt`）

`suspend fun register(result: LookupResult): Book`: 画面が持っている取得結果から `Book` を作る（**取得し直さない**）。
`metadataSource` は `result.source`、`volume` も保存する。`coverUrl` があれば `CoverDownloader` で取得して `CoverStore` に保存する
（失敗しても蔵書は残し、表紙なしにする）。

`CoverDownloader.download(url): ByteArray?` + 形式:
`https` のみ、ホストは `books.google.com` / `books.googleusercontent.com` のみ、
リダイレクトは自分でたどって 3 回まで（行き先も同じ検査。OkHttp の自動リダイレクトは切る）、2MB まで、
`Content-Type` が `image/jpeg` / `image/png` / `image/webp`。満たさなければ `null`。

### 所持数

結果カードの「登録済みです（N 冊）」の N は `BookDao.countByIsbn(isbn13)`。

### 画面（`LookupRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | ISBN で探す |
| 入力欄 | `OutlinedTextField`、プレースホルダー「ISBN（例: 9784101010014）」、数字キーボード、IME アクションは検索、画面を開いたらフォーカス |
| ボタン | 「探す」（`Button`）。IME の検索でも同じ |
| 結果 | 入力欄の下に結果カード。何も探していないときは出さない |

### 結果カード（`ui/lookup/LookupResultCard.kt`。「ISBN で探す」と「スキャン」で共用）

引数は表示状態（下表）・所持数・`cancelable: Boolean`（既定 `false`）と、「登録」「追加する」「手入力で登録」「詳細を見る」「キャンセルする」のコールバック。

| 状態 | 表示 |
|---|---|
| 取得中 | `CircularProgressIndicator` と「書誌情報を取得しています…」 |
| 書誌あり・未所持 | `Card` に表紙（72×102dp、`ContentScale.Crop`。`coverUrl` を Coil でそのまま表示。無ければ同じ大きさの `surfaceVariant` の箱）・書名（`displayTitle`、`titleMedium`）・著者・出版社 +「登録」（`Button`） |
| 書誌あり・所持済み | 上記 +「登録済みです（N 冊）。もう 1 冊追加しますか？」+ ボタンは「追加する」 |
| 書誌なし（`NotFound`） | `tertiaryContainer` 色の `Card` に「見つかりませんでした」+「手入力で登録」（`TextButton` → `BookNewRoute(isbn)`） |
| 取得できない（`Unavailable`） | 同じ色の `Card` に「書誌情報を取得できませんでした。通信状態を確かめてください。」+「手入力で登録」 |
| ISBN として不正 | 同じ色の `Card` に「ISBN として正しくありません」 |
| 登録中 | 「登録」「追加する」を押せなくする |
| 登録後 | `primaryContainer` 色の `Card` に「登録しました: <書名>」+「詳細を見る」（`TextButton` → `BookDetailRoute`） |

`cancelable` のときは「登録」/「追加する」の右に「キャンセルする」（`OutlinedButton`）を横に並べ、
「見つかりませんでした」「取得できませんでした」「ISBN として正しくありません」の表示にも付ける。

### テスト

- **外部へは接続しない。** クライアントは MockWebServer に向ける。
- 応答のサンプルを `app/src/test/resources/ndl/`（見つかる・巻数あり・該当なし。該当なしは `item` の無い RSS）と
  `app/src/test/resources/google/`（見つかる・`totalItems: 0`）に置く。
- 観点: NDL で見つかる（巻数と著者名の正規化を含む）/ NDL で見つかり表紙は Google から /
  NDL で見つかり Google が失敗しても表紙なしで返る / NDL に無く Google で見つかる / どちらにも無い（`NotFound`）/
  どちらも失敗（`Unavailable`）/ NDL がタイムアウトして Google で見つかる / NDL が 429 → 再試行で見つかる /
  キーがあるときだけ `key` と `X-Android-*` ヘッダーが付く /
  表紙の取得失敗でも蔵書は作られる / 許可外ホスト・`http`・大きすぎる・形式違いの表紙は取得しない / リダイレクトの上限と行き先の検査。
- 画面: 結果カードの各状態の表示 / `cancelable` で「キャンセルする」が付き、無ければ付かない /
  ViewModel（クライアントを差し替えて）で「探す」→ 結果 →「登録」→「登録しました」と所持数の反映。

## バーコードスキャン（`ScanRoute`）

### ライブラリ

CameraX の `LifecycleCameraController` + `PreviewView`（`AndroidView` で置く）と、
`MlKitAnalyzer`（`androidx.camera:camera-mlkit-vision`）+ ML Kit の `BarcodeScanning`（モデル同梱版）。
`BarcodeScannerOptions` は `FORMAT_EAN_13` だけ。解析の座標系は `COORDINATE_SYSTEM_VIEW_REFERENCED`。

### 権限

`AndroidManifest.xml` に `android.permission.CAMERA`（`<uses-feature android:name="android.hardware.camera" android:required="false"/>` も）。
「カメラを起動」を押したとき、未許可なら `RequestPermission` で求める。拒否されたら状態表示を「カメラが許可されていません」にする。
振動のため `android.permission.VIBRATE` も宣言する。

### 画面

スマホで結果カードまでスクロール無しで見えるよう、上から次の順に詰めて置く。

- 見出し「スキャン」（`TopAppBar`）
- 1 行のボタン: 「カメラを起動」（`Button`）「停止」（`OutlinedButton`。起動するまで押せない）
- プレビュー（幅いっぱい・高さ 240dp。`PreviewView.ScaleType.FILL_CENTER` で横長に切り抜く）
- 状態表示（`liveRegion = Polite`）
- 結果カード（`cancelable = true`）

| 時点 | 状態表示の文言 |
|---|---|
| 初期 | 「カメラを起動」を押してください |
| 起動中 | カメラを起動しています… |
| 起動後・キャンセル後 | バーコードを映してください |
| 停止後 | 停止しました |
| ISBN として処理したとき | <値> を読み取りました |
| 権限が拒否された | カメラが許可されていません |
| 背面カメラが無い | カメラが見つかりません |
| それ以外の失敗 | カメラを使えません（<例外のクラス名>） |

- 背面カメラ（`CameraSelector.DEFAULT_BACK_CAMERA`）を使う。起動したら、対応していればズーム倍率を 2（`zoomState` の min〜max に収める）にする。
  フォーカスは CameraX の既定（連続 AF）に任せる。
- 「停止」・タブの切り替え・画面を離れたとき（`DisposableEffect` / ライフサイクル）にカメラを止める（`unbind()`）。
- 登録してもカメラは止めず、続けて次の本を読める。

### 読み取った値の扱い（`ScanViewModel`）

| 値 | 扱い |
|---|---|
| 978 / 979 で始まる 13 桁 | ISBN として処理する |
| それ以外（192 で始まる価格コードなど） | 黙って無視する |
| 直前 3 秒以内に処理したのと同じ値 | 無視する（二重読み取り防止。時刻はテストで差し替えられるようにする） |
| 結果カードを処理中（取得中・登録中） | 無視する |

ISBN として処理するときは、振動（`VibrationEffect.createOneShot(100, DEFAULT_AMPLITUDE)`）とビープ音
（`ToneGenerator(AudioManager.STREAM_NOTIFICATION, 80)` の `TONE_PROP_BEEP` を 120ms）で知らせ、
`BibliographicLookup` で取得して結果カードに出す（`Isbn.normalize` が `null` なら「ISBN として正しくありません」）。
「キャンセルする」は結果カードを消し、直前の値を忘れる（同じ本をすぐ読み直せる）。カメラは止めない。

### テスト

- `ScanViewModel`: ISBN の値だけを処理する / 価格コードは無視 / 3 秒以内の同じ値は無視し、3 秒を過ぎれば処理する /
  処理中の読み取りは無視 / キャンセルで結果が消え、同じ値をすぐ処理できる / 登録後も読み取りを続けられる。
- 画面（状態を渡して描く関数）: 初期の文言とボタンの有効・無効 / 状態表示の各文言 / 結果カードに「キャンセルする」が付く。
- カメラの映像と読み取りは自動テストしない（実機で手動で確かめる）。
