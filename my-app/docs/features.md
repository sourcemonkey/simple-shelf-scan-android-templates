# 機能: 書誌情報の取得・登録・バーコードスキャン

## 書誌情報の取得

### 処理（`lookup/BibliographicLookup.kt`）

`suspend fun lookup(isbn13: String): LookupOutcome`。`LookupOutcome` は次の 3 つ（`sealed interface`）:

| 値 | いつ |
|---|---|
| `Found(result: LookupResult)` | どこかで書名が取れた |
| `NotFound` | 少なくとも 1 つの取得元が「該当なし」と答え、どこでも書名が取れなかった |
| `Unavailable` | すべての取得元が失敗した（通信できない・タイムアウト・429・5xx・解析失敗） |

`LookupResult`（`data class`）: `isbn13` `title` `authors` `publisher` `publishedOn` `source`（`MetadataSource`）`coverUrl`。

1. 国立国会図書館サーチ → Google Books の順に問い合わせ、**書名が取れた最初の結果**を採る
2. 表紙（`coverUrl`）は Google Books の `imageLinks.thumbnail` だけを使う。NDL で書名が取れたときも Google Books に
   問い合わせて表紙だけを採る（Google が失敗・該当なしなら表紙なしで NDL の結果を返す）。
   NDL の表紙 URL（`/thumbnail/<isbn13>.jpg`）は CloudFront が 403 を返すため使わない。

| 取得元 | クラス（`lookup/`） | リクエスト | 取り出す値 |
|---|---|---|---|
| 国立国会図書館サーチ | `NdlSearchClient` | `GET https://ndlsearch.ndl.go.jp/api/opensearch?isbn=<isbn13>`（RSS / XML） | 最初の `item` の `dc:title`（`dcndl:volume` があれば半角スペースで連結）/ `dc:creator`（正規化して重複を除き、`、` で連結）/ `dc:publisher` / `dcterms:issued` |
| Google Books | `GoogleBooksClient` | `GET https://www.googleapis.com/books/v1/volumes?q=isbn:<isbn13>`（キーがあれば `&key=`） | `items[0].volumeInfo` の `title`（`subtitle` があれば全角空白で連結）/ `authors`（`、` で連結）/ `publisher` / `publishedDate` / `imageLinks.thumbnail`（`http:` は `https:` にする） |

- 各クライアントは `OkHttpClient` と接続先のベース URL（`HttpUrl`）をコンストラクタで受け取る（テストで MockWebServer に向けるため）。
  `GoogleBooksClient` は API キー（`String`。空なら付けない）もコンストラクタで受け取る（本番は `BuildConfig.GOOGLE_BOOKS_API_KEY`）。
  戻り値は「見つかった値 / 該当なし / 失敗」を区別できる形にする。
- HTTP は OkHttp（`AppContainer` の 1 つを共有。Coil もこれを使う）。接続・読み取りのタイムアウトは各 3 秒。
  書誌情報のリクエストには `User-Agent: ShelfScan` を付ける（表紙の取得には付けない）。
  通信は `Dispatchers.IO` で行う。失敗は `Log.w`（タグ `ShelfScan`）を出して「その取得元では失敗」として次へ進む（アプリのコードでは再試行しない。OkHttp の再試行の設定は既定のまま）。
  ログに出すのは取得元の名前と、HTTP ステータスか例外のクラス名だけ（URL には API キーが入るので、URL・例外のメッセージ・`Throwable` は渡さない）。
- JSON は kotlinx.serialization（`ignoreUnknownKeys = true`）。XML は `DocumentBuilderFactory`（`isNamespaceAware = true`。
  要素は `getElementsByTagNameNS(名前空間 URI, ローカル名)` で引く。JVM のテストでもそのまま動く）。
- NDL の名前空間 URI: `dc` = `http://purl.org/dc/elements/1.1/`、`dcterms` = `http://purl.org/dc/terms/`、
  `dcndl` = `http://ndl.go.jp/dcndl/terms/`（`rss`・`channel`・`item` は名前空間なし）。テストのサンプルも同じ URI で書く。
  ルート要素が `rss` でなければ「失敗」、`item` が無いか最初の `item` に `dc:title` が無ければ「該当なし」。
- Google Books は `items` が無いか空、または `items[0].volumeInfo.title` が無い（空白だけ）なら「該当なし」（表紙も採らない）。
- 出版日は `YYYY` / `YYYY-MM` / `YYYY-MM-DD` に正規化できたものだけ入れる（できなければ `null`）。
  NDL は `2003.6` のように `.` 区切り・月が 1 桁で返るため、`-` 区切り・2 桁に直す（`2003-06`）。
- NDL の `dc:creator` は目録形式（`永野, 護, 1960-`）で、同じ人が `夏目, 漱石` と `夏目 漱石` のように重複して返る。
  `NdlSearchClient.normalizeCreator` で `,` で分け、年だけの部分（`^[\d?-]+$`）を捨てて半角スペースでつなぐ（`永野 護`）。

### 登録（`lookup/BookRegistration.kt`）

`suspend fun register(result: LookupResult): Book`: 画面が持っている取得結果から `Book` を作って保存する（**取得し直さない**）。
`metadataSource` は `result.source`、`coverUrl` もそのまま保存する（画像はダウンロードしない）。

### 画面（`LookupRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | ISBN で探す |
| 入力欄 | `OutlinedTextField`、プレースホルダー「ISBN（例: 9784101010014）」、`KeyboardType.Ascii`（ISBN-10 の末尾 `X` を打てるように）、IME アクションは検索 |
| ボタン | 「探す」（`Button`）。IME の検索でも同じ。入力を `Isbn.normalize` し、`null` なら取得せず結果カードを「ISBN として不正」にする。取得中に押したら前の取得を取り消して探し直し、登録中は何もしない（ボタンは常に押せる表示） |
| 結果 | 入力欄の下に結果カード。何も探していないときは出さない |

### 結果カード（`ui/lookup/LookupResultCard.kt`。「ISBN で探す」と「スキャン」で共用）

引数は表示状態（下表）・`cancelable: Boolean`（既定 `false`）と、「登録」「手入力で登録」「詳細を見る」「キャンセルする」のコールバック。

| 状態 | 表示 |
|---|---|
| 取得中 | `Card` に入れず、`CircularProgressIndicator` と「書誌情報を取得しています…」を横に並べる（左寄せ、間は 16dp） |
| 書誌あり | `Card` に表紙（72×102dp、`ContentScale.Crop`。`coverUrl` を Coil で表示。無ければ同じ大きさの `surfaceVariant` の箱）・書名（`titleMedium`）・著者・出版社 +「登録」（`Button`） |
| 書誌なし（`NotFound`） | `tertiaryContainer` 色の `Card` に「見つかりませんでした」+「手入力で登録」（`TextButton` → `BookNewRoute(isbn)`） |
| 取得できない（`Unavailable`） | 同じ色の `Card` に「書誌情報を取得できませんでした。通信状態を確かめてください。」+「手入力で登録」 |
| ISBN として不正 | 同じ色の `Card` に「ISBN として正しくありません」 |
| 登録中 | 「登録」と「キャンセルする」を押せなくする |
| 登録後 | `primaryContainer` 色の `Card` に「登録しました: <書名>」+「詳細を見る」（`TextButton` → `BookDetailRoute`） |

`cancelable` のときは「登録」の左に「キャンセルする」（`OutlinedButton`）を横に並べ、
「見つかりませんでした」「取得できませんでした」「ISBN として正しくありません」の表示にも付ける。
どの表示でも「キャンセルする」はボタンの行（右寄せ）の左端に置く。

### テスト

- **外部へは接続しない。** クライアントは MockWebServer に向ける。
- 応答のサンプルを `app/src/test/resources/ndl/`（見つかる・巻数あり・該当なし。該当なしは `item` の無い RSS）と
  `app/src/test/resources/google/`（見つかる・`totalItems: 0`・書名なし。書名なしは `items[0].volumeInfo` に `title` が無く `imageLinks.thumbnail` がある JSON）に置く。
- 観点: NDL で見つかる（巻数の連結と著者名の正規化を含む）/ NDL で見つかり表紙は Google から /
  NDL に無く Google で見つかる / NDL で見つかり Google は書名なし（表紙なし）/ どちらにも無い（`NotFound`）/ どちらも失敗（`Unavailable`）/
  キーがあるときだけ `key` が付く。

## バーコードスキャン（`ScanRoute`）

### ライブラリ

CameraX の `LifecycleCameraController` + `PreviewView`（`AndroidView` で置く）と、
`MlKitAnalyzer`（`androidx.camera:camera-mlkit-vision`）+ ML Kit の `BarcodeScanning`（モデル同梱版）。
`BarcodeScannerOptions` は `FORMAT_EAN_13` だけ。解析の座標系は `ImageAnalysis.COORDINATE_SYSTEM_VIEW_REFERENCED`（`CameraController` の同名の定数は非推奨）。
`LocalLifecycleOwner` は `androidx.lifecycle.compose` から import する（`androidx.compose.ui.platform` のものは非推奨）。

### 権限

`AndroidManifest.xml` に `android.permission.CAMERA`（`<uses-feature android:name="android.hardware.camera" android:required="false"/>` も）。
「カメラを起動」を押したとき、未許可なら `RequestPermission` で求める。拒否されたら状態表示を「カメラが許可されていません」にする。
振動のため `android.permission.VIBRATE` も宣言する。

### 画面

スマホで結果カードまでスクロール無しで見えるよう、上から次の順に詰めて置く。

- 見出し「スキャン」（`TopAppBar`）
- 1 行のボタン（右寄せ）: 左から「停止」（`OutlinedButton`。起動後だけ押せる。起動前・停止後・権限の拒否や起動の失敗の後は押せない）「カメラを起動」（`Button`）
- プレビュー（左右の余白の内側いっぱい・高さ 240dp・角丸 12dp（`shapes.medium`）。`PreviewView.ScaleType.FILL_CENTER` で横長に切り抜く。
  角丸の切り抜きを効かせるため `implementationMode` は `COMPATIBLE`。起動前・停止後の見た目は指定しない）
- 状態表示（`liveRegion = Polite`）
- 結果カード（`cancelable = true`）

ボタン・プレビュー・状態表示は 1 つのまとまりで間は 8dp、状態表示と結果カードの間は 16dp。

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

- 背面カメラ（`CameraSelector.DEFAULT_BACK_CAMERA`）を等倍で使う（ズームすると機種によってバーコードが見切れる）。
  `setZoomRatio` / `setLinearZoom` は呼ばず、ピンチでのズームも `isPinchToZoomEnabled = false` で切る。
  フォーカスは CameraX の既定（連続 AF）に任せる。
- 「停止」・タブの切り替え・画面を離れたとき（`DisposableEffect` / ライフサイクル）にカメラを止める（`unbind()`）。
  タブの切り替え・画面を離れた・アプリが背面に回った（`ON_STOP`）ときは、起動中か起動後なら状態表示を「停止しました」にし、
  それ以外は変えない。戻っても自動では起動しない。
- 起動後でないときの「キャンセルする」は結果カードだけを消し、状態表示は変えない。
- 起動は `ProcessCameraProvider.getInstance(context)` の完了を待つ → `hasCamera(CameraSelector.DEFAULT_BACK_CAMERA)` が `false` なら「背面カメラが無い」
  → `controller.bindToLifecycle(owner)` の順に行う（`LifecycleCameraController.bindToLifecycle` はカメラが無くても例外を投げない）。
  `bindToLifecycle` が例外なく戻った時点を「起動後」とする。それまでの例外は「それ以外の失敗」にし、
  その後に非同期で起きるカメラの失敗は監視しない。
- 「カメラを使えません（<例外のクラス名>）」は、起動の失敗が `ExecutionException` に包まれていれば原因の例外の単純名を出す。
- 起動中・起動後の「カメラを起動」は何もしない。
- 登録してもカメラは止めず、続けて次の本を読める。

### 読み取った値の扱い（`ScanViewModel`）

上の行から順に当てはめ、最初に当たった行の扱いにする。

| 値 | 扱い |
|---|---|
| 978 / 979 で始まる 13 桁 | ISBN として処理する |
| それ以外（192 で始まる価格コードなど） | 黙って無視する |
| カメラの起動後でない（停止の後に届いた値など） | 無視する |
| 直前に処理した値と同じで、その値を最後に受け取ってから 3 秒以内 | 無視し、受け取った時刻を更新する（映し続けている間は読み直さない。3 秒以上映らなければ処理し直す。時刻はコンストラクタで受け取る `() -> Long` でテストから差し替える） |
| 結果カードを処理中（取得中・登録中） | 無視する |

ISBN として処理するときは、振動（`VibrationEffect.createOneShot(100, DEFAULT_AMPLITUDE)`）とビープ音
（`ToneGenerator(AudioManager.STREAM_NOTIFICATION, 80)` の `TONE_PROP_BEEP` を 120ms）で知らせ、
`BibliographicLookup` で取得して結果カードに出す（`Isbn.normalize` が `null` なら「ISBN として正しくありません」）。
振動とビープ音はコンストラクタで受け取る `ScanFeedback`（`fun interface`）経由で鳴らす（テストでは何もしない実装を渡す）。
`ScanViewModel` は取得・登録を `BibliographicLookup`・`BookRegistration` の関数型（`suspend (String) -> LookupOutcome` など）で受け取る。
「キャンセルする」は結果カードを消し、直前の値を忘れる（同じ本をすぐ読み直せる）。カメラは止めない。

### テスト

- `ScanViewModel`（`kotlinx-coroutines-test`。`Dispatchers.setMain` を使う）: ISBN の値だけを処理する / 価格コードは無視 /
  起動後でない値は無視 / 3 秒以内の同じ値は無視し、届き続ける限り 3 秒を過ぎても無視する / 同じ値が 3 秒以上届かなければ処理する /
  処理中の読み取りは無視 / 処理中も映し続けた同じ値は、処理の完了後も読み直さない / キャンセルで結果が消え、同じ値をすぐ処理できる。
- カメラの映像と読み取りは自動テストしない（実機で手動で確かめる）。
