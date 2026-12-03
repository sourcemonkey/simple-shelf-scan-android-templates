# 仕様（構成・データ・画面）

## パッケージ構成（`app/src/main/java/com/example/shelfscan/`）

| 置き場 | 中身 |
|---|---|
| 直下 | `ShelfScanApplication`（`AppContainer` を 1 つ持つ）、`MainActivity`（`enableEdgeToEdge()` を呼び、`setContent` で `ShelfScanApp` を出すだけ）、`AppContainer` |
| `data/` | `AppDatabase`、`Book`（Room の `@Entity`）、`BookDao`、`BookRepository` |
| `domain/` | `Isbn`、`BookInput` と `BookValidator`、`MetadataSource` |
| `lookup/` | 書誌情報の取得と登録（`docs/features.md`） |
| `ui/` | `ShelfScanApp`（`Scaffold`・下部タブ・`NavHost`・`SnackbarHost`・本棚の FAB）、`Routes`、`theme/` |
| `ui/books/` | 本棚・詳細・登録の画面と ViewModel |
| `ui/lookup/` | 「ISBN で探す」の画面と ViewModel、結果カード `LookupResultCard` |
| `ui/scan/` | スキャンの画面と ViewModel |

- `AppContainer` は `AppDatabase`・`BookRepository`・`OkHttpClient`・取得クライアントなどを `lazy` で作って持つ。
  ViewModel は `viewModelFactory { initializer { … } }` で `AppContainer` から受け取る（Hilt は使わない）。
- 画面の状態は ViewModel の `StateFlow<…UiState>` で持ち、Composable は `collectAsStateWithLifecycle()` で読む。
  入力欄（`value: String` 版の `OutlinedTextField`）のある画面は、カーソルと変換中の文字が崩れないよう
  `collectAsStateWithLifecycle(context = Dispatchers.Main.immediate)` で読む。
- テーマは Material 3 の既定（dynamic color は使わない。ライト / ダークは端末に従う）。

## データ

### `books`（1 行＝1 冊）

| カラム（プロパティ） | 型 | 制約 | 備考 |
|---|---|---|---|
| `id` | `Long` | 主キー・自動採番 | |
| `isbn13`（`isbn13`） | `String?` | | 同じ本を複数冊持てる（一意にしない） |
| `title` | `String` | 必須 | |
| `authors` | `String?` | | 複数は `、` で連結 |
| `publisher` | `String?` | | |
| `published_on`（`publishedOn`） | `String?` | | `YYYY` / `YYYY-MM` / `YYYY-MM-DD`（手入力の値は形式を検査しない） |
| `metadata_source`（`metadataSource`） | `String` | 必須・既定 `manual` | `manual` / `ndl` / `google`（`MetadataSource` の値）。既定は `@ColumnInfo(defaultValue = "manual")` と Kotlin の既定値の両方に書く |
| `cover_url`（`coverUrl`） | `String?` | | 表紙の URL（Google Books から取れたときだけ。表示は Coil に URL を渡す） |
| `created_at`（`createdAt`） | `Long` | | エポックミリ秒 |

- `AppDatabase` は `version = 1`、`exportSchema = true`、DB ファイル名は `shelfscan.db`。スキーマは `app/schemas/` に書き出して追跡する。
- `BookDao`: `observeAll(): Flow<List<Book>>`（新しい順。`created_at DESC, id DESC`）、`observe(id)`、`insert`、`delete`。

### `Isbn`（`domain/Isbn.kt`。`object`）

- `Isbn.normalize(value: String?): String?` → ISBN-13 か `null`。ハイフン・空白を除き、ISBN-10（末尾 `X` 可。小文字も可）は
  チェックディジットを検証して ISBN-13 に変換する。ISBN-13 は 978 / 979 で始まりチェックディジットが正しいこと。
- `Isbn.isValid13(value: String): Boolean` → 978 / 979 で始まりチェックディジットが正しい 13 桁の数字なら `true`（ハイフン・空白は除かない）。

### 入力の検査（`BookValidator`）

`BookInput`（フォームの値。すべて文字列）を検査し、`List<BookError>` を返す。`BookError` は `enum class BookError(@StringRes val messageRes: Int)` で、
文言は `strings.xml` に置き、画面で `stringResource` に変える（テストは `BookError` の値を比べる）。

| 条件 | 文言 |
|---|---|
| 書名が空白だけ | 書名を入力してください |
| ISBN が空白だけでなく `Isbn.normalize` が `null` | ISBN が正しくありません |

`BookInput.toBook(createdAt: Long): Book` で保存用に変換する。前後の空白は除き、空の項目は `null` にする。ISBN は正規化した ISBN-13 にする。

## 画面と遷移

Navigation Compose の型安全なルート（`@Serializable` の `object` / `data class`）を `ui/Routes.kt` に置く。

| ルート | 画面 | 下部タブ |
|---|---|---|
| `BooksRoute` | 本棚 | 表示（「本棚」） |
| `ScanRoute` | スキャン | 表示（「スキャン」） |
| `LookupRoute` | ISBN で探す | 表示（「ISBN で探す」） |
| `BookDetailRoute(id: Long)` | 詳細 | 隠す |
| `BookNewRoute(isbn: String? = null)` | 手入力で登録 | 隠す |

- 起動直後は本棚。下部タブは `NavigationBar` で、並びは 本棚・スキャン・ISBN で探す。アイコンは 本棚=`Icons.AutoMirrored.Filled.LibraryBooks`、
  スキャン=`Icons.Filled.QrCodeScanner`、ISBN で探す=`Icons.Filled.Search`。タブの切り替えは各タブの状態を保つ
  （`popUpTo(startDestination) { saveState = true }`・`launchSingleTop`・`restoreState`）。
- 各画面の上部は `TopAppBar`（見出しは下表）。下部タブを隠す画面は左に戻るボタン（`contentDescription`「戻る」）。
- `Scaffold` の分担: `ShelfScanApp` の `Scaffold` は下部タブ・`SnackbarHost`・本棚の FAB を持ち、`contentWindowInsets` は 0、
  `NavHost` に `padding(innerPadding).consumeWindowInsets(innerPadding)` を付ける。下部タブを隠す画面では `SnackbarHost` に
  `navigationBarsPadding()` を付ける。各画面は自分の `Scaffold` で `TopAppBar` を出す。
- スナックバーは `ShelfScanApp` の `SnackbarHostState` 1 つで出し、画面を移った後も表示が続くようにする。
  コールバックの中で文言を取るときは `LocalResources.current.getString(...)` を使う（`LocalContext.current` 経由は Android Lint のエラー）。
- 入力欄のある画面（手入力で登録・ISBN で探す）は、内容を縦スクロールの `Column` に置いて `imePadding()` を付ける（キーボードに隠れない）。

### 本棚（`BooksRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | 本棚 |
| 一覧 | `LazyColumn` に 1 冊 1 行の `ListItem`: 先頭に表紙（48×68dp、`ContentScale.Crop`。無ければ同じ大きさの `surfaceVariant` の箱）、見出し（末尾の `content` ラムダ。`headlineContent` 引数の版は非推奨）に書名、補足に著者。行のタップで詳細へ |
| 0 件 | 「蔵書がありません。」 |
| FAB | `ShelfScanApp` の `Scaffold` の `floatingActionButton` に置き、本棚のときだけ出す（スナックバーが FAB を避ける）。`ExtendedFloatingActionButton`（追加アイコン +「手入力で登録」）→ `BookNewRoute()`。アイコンの `contentDescription` は「手入力で登録」（`text` は読み上げ情報に出ない） |

### 詳細（`BookDetailRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | 書名 |
| 表紙 | 上部中央に幅 160dp・縦横比 5:7（無ければ同じ大きさの `surfaceVariant` の箱）。表紙と最初の項目の間は 24dp |
| 項目 | ISBN・書名・著者・出版社・出版日・取得元 を「ラベル / 値」で縦に並べる。値が無い項目は「—」。取得元は `manual`=手入力、`ndl`=国立国会図書館サーチ、`google`=Google Books |
| ボタン | 「削除」（`TextButton`、文字色は `error`） |
| 削除の確認 | `AlertDialog`「削除しますか？」、確定「削除」・取り消し「キャンセル」。削除したら本棚へ戻り、スナックバー「削除しました: <書名>」 |

### 手入力で登録（`BookNewRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | 手入力で登録 |
| 「ISBN で探す」 | フォームの上に `TextButton`「ISBN で探す」（右寄せ。上からこのボタン・エラー・入力欄）。戻る履歴に `LookupRoute` があればそこまで戻る（`popBackStack<LookupRoute>(inclusive = false)`）。無ければ登録画面を閉じてから「ISBN で探す」タブへ切り替える |
| エラー | フォームの上に `errorContainer` 色の `Card` で `BookValidator` の文言を 1 行ずつ |
| 入力欄 | `OutlinedTextField`、ラベルは ISBN・書名・著者・出版社・出版日。ISBN は `KeyboardType.Ascii`（ISBN-10 の末尾 `X` を打てるように）、出版日のプレースホルダー「YYYY / YYYY-MM / YYYY-MM-DD」。`BookNewRoute(isbn)` は ISBN の初期値にする |
| ボタン | 左から「キャンセル」（`TextButton`。前の画面へ戻る）「保存」（`Button`） |
| 保存後 | 詳細へ移り（登録画面は戻る履歴から外す）、スナックバー「登録しました: <書名>」 |

### ISBN で探す（`LookupRoute`）と結果カード

`docs/features.md`「画面」を参照。

### スキャン（`ScanRoute`）

`docs/features.md`「バーコードスキャン」を参照。

## レイアウトの共通値

値は Material 3 の既定に合わせる。各画面の表に書いた寸法がこれより優先する。文字の大きさ・色・横向きは Material 3 の既定のまま。

| 対象 | 値 |
|---|---|
| 画面の左右の余白 | 16dp（`ListItem` は自前で 16dp を持つので、一覧には付けない） |
| 見出し（`TopAppBar`）の直下・画面の下端 | 16dp（一覧（`LazyColumn`）を除く） |
| 要素の縦の間隔 | 同じまとまりの中は 8dp、まとまりの間は 16dp |
| フォームの入力欄 | 幅いっぱい、欄の間は 8dp |
| ボタンの並び | どの画面も横に並べて右寄せ（単独のボタンも右寄せ）、間は 8dp。主のボタン（`Button`）を右端に置く |
| `Card` の内側 | 16dp。表紙と文字の間は 16dp、文字の行の間は 4dp、文字とボタンの間は 8dp |
| 表紙の角 | 4dp の角丸（`MaterialTheme.shapes.extraSmall`） |
| 「ラベル / 値」の並び（詳細） | ラベルは `labelMedium`・`onSurfaceVariant`、値は `bodyLarge`。ラベルと値の間は 2dp、項目の間は 12dp |
| FAB があるときの一覧 | `LazyColumn` の `contentPadding` の下を 88dp にする（最後の行が FAB に隠れない） |
| 押せる要素の大きさ | 最小 48dp（Material の既定のコンポーネントを使えば満たす） |

## テスト（`app/src/test/`。JUnit 4 の JVM テストだけ）

テスト関数名は英語の camelCase にする（ktlint が日本語の名前を通さない）。

- `Isbn`: ISBN-13（978 / 979）/ チェックディジット誤り / ISBN-10 → 13（末尾 `X` を含む。例: `080442957X` → `9780804429573`）/
  ハイフン・空白 / 桁数違い / 空・`null`。
- `BookValidator`: 上表の各条件 / 正常な入力でエラーなし。`BookInput.toBook`: 前後の空白が除かれ、空の項目が `null`、ISBN が ISBN-13 になる。
- DB・画面・遷移は自動テストしない（エミュレータで確かめる）。
