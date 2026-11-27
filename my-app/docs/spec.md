# 仕様（構成・データ・画面）

## パッケージ構成（`app/src/main/java/com/example/shelfscan/`）

| 置き場 | 中身 |
|---|---|
| 直下 | `ShelfScanApplication`（`AppContainer` を 1 つ持つ）、`MainActivity`（`setContent` で `ShelfScanApp` を出すだけ）、`AppContainer` |
| `data/` | `AppDatabase`、`Book`（Room の `@Entity`）、`BookDao`、`BookRepository`、`CoverStore` |
| `domain/` | `Isbn`、`BookInput` と `BookValidator`、`MetadataSource` |
| `lookup/` | 書誌情報の取得と登録（`docs/features.md`） |
| `ui/` | `ShelfScanApp`（`Scaffold`・下部タブ・`NavHost`・`SnackbarHost`）、`Routes`、`theme/` |
| `ui/books/` | 本棚・詳細・登録/編集の画面と ViewModel |
| `ui/lookup/` | 「ISBN で探す」の画面と ViewModel、結果カード `LookupResultCard` |
| `ui/scan/` | スキャンの画面と ViewModel |

- `AppContainer` は `AppDatabase`・`BookRepository`・`CoverStore`・`OkHttpClient`・取得クライアントなどを `lazy` で作って持つ。
  ViewModel は `viewModelFactory { initializer { … } }` で `AppContainer` から受け取る（Hilt は使わない）。
- 画面の状態は ViewModel の `StateFlow<…UiState>` で持ち、Composable は `collectAsStateWithLifecycle()` で読む。
  Composable は「状態を受け取って描く関数」と「ViewModel とつなぐ関数」に分け、テストは前者に状態を渡して行う。
- テーマは Material 3 の既定（dynamic color は使わない。ライト / ダークは端末に従う）。

## データ

### `books`（1 行＝1 冊）

| カラム（プロパティ） | 型 | 制約 | 備考 |
|---|---|---|---|
| `id` | `Long` | 主キー・自動採番 | |
| `isbn13`（`isbn13`） | `String?` | インデックス（一意にしない） | 同じ本を複数冊持てる |
| `title` | `String` | 必須 | 巻数を含めない |
| `volume` | `String?` | | 巻数（NDL の `dcndl:volume`。例: `19`） |
| `authors` | `String?` | | 複数は `、` で連結 |
| `publisher` | `String?` | | |
| `published_on`（`publishedOn`） | `String?` | | `YYYY` / `YYYY-MM` / `YYYY-MM-DD` |
| `metadata_source`（`metadataSource`） | `String` | 必須・既定 `manual` | `manual` / `ndl` / `google`（`MetadataSource` の値） |
| `cover_file`（`coverFile`） | `String?` | | `filesDir/covers/` の下のファイル名 |
| `created_at`（`createdAt`） | `Long` | インデックス | エポックミリ秒 |
| `updated_at`（`updatedAt`） | `Long` | | エポックミリ秒 |

- `AppDatabase` は `version = 1`、`exportSchema = true`。スキーマは `app/schemas/` に書き出して追跡する。
  以後カラムを変えるときは `version` を上げ、`AutoMigration` か `Migration` を書く（破壊的マイグレーションにしない）。
- `Book.displayTitle`: 画面に出す書名。`volume` があれば `title` + 半角スペース + `volume`（例: `ファイブスター物語 19`）。
  一覧・詳細の見出し・結果カード・スナックバーはこれを使う。
- `BookDao`:
  - `observeAll(query: String): Flow<List<Book>>` — 新しい順（`created_at DESC, id DESC`）。`query` が空でなければ
    `title || ' ' || IFNULL(volume, '')`・`authors`・`publisher` のどれかに部分一致（`LIKE … ESCAPE '\'`）。
    `%`・`_`・`\` は `BookRepository` が `\` でエスケープしてから渡す。
  - `observe(id)`、`insert`、`update`、`delete`、`countByIsbn(isbn13): Int`。

### 表紙（`CoverStore`）

- `filesDir/covers/<UUID>.<jpg|png|webp>` に保存し、ファイル名だけを `cover_file` に入れる。表示は Coil に `File` を渡す（縮小は Coil に任せる）。
- 受け付けるのは JPEG / PNG / WebP（先頭のバイトで判定する）、5MB まで。
- 表紙を差し替えた・外した・蔵書を削除したときは古いファイルを消す（DB の更新が成功した後）。

### `Isbn`（`domain/Isbn.kt`。`object`）

- `Isbn.normalize(value: String?): String?` → ISBN-13 か `null`。ハイフン・空白を除き、ISBN-10（末尾 `X` 可。小文字も可）は
  チェックディジットを検証して ISBN-13 に変換する。ISBN-13 は 978 / 979 で始まりチェックディジットが正しいこと。
- `Isbn.isValid13(value: String): Boolean`。

### 入力の検査（`BookValidator`）

`BookInput`（フォームの値。すべて文字列、表紙は選んだ画像の `Uri?` と「外す」指定）を検査し、エラーの文言のリストを返す。

| 条件 | 文言 |
|---|---|
| 書名が空白だけ | 書名を入力してください |
| ISBN が空でなく `Isbn.normalize` が `null` | ISBNは正しい ISBN ではありません |
| 表紙が JPEG / PNG / WebP でない | 表紙は JPEG / PNG / WebP のいずれかにしてください |
| 表紙が 5MB を超える | 表紙は 5MB 以下にしてください |

前後の空白は除き、空の項目は `null` で保存する。ISBN は正規化した ISBN-13 で保存する。

## 画面と遷移

Navigation Compose の型安全なルート（`@Serializable` の `object` / `data class`）を `ui/Routes.kt` に置く。

| ルート | 画面 | 下部タブ |
|---|---|---|
| `BooksRoute` | 本棚 | 表示（「本棚」） |
| `ScanRoute` | スキャン | 表示（「スキャン」） |
| `LookupRoute` | ISBN で探す | 表示（「ISBN で探す」） |
| `BookDetailRoute(id: Long)` | 詳細 | 隠す |
| `BookNewRoute(isbn: String? = null)` | 手入力で登録 | 隠す |
| `BookEditRoute(id: Long)` | 編集 | 隠す |

- 起動直後は本棚。下部タブは `NavigationBar`。アイコンは 本棚=`Icons.AutoMirrored.Filled.LibraryBooks`、
  スキャン=`Icons.Filled.QrCodeScanner`、ISBN で探す=`Icons.Filled.Search`。タブの切り替えは各タブの状態を保つ
  （`popUpTo(startDestination) { saveState = true }`・`launchSingleTop`・`restoreState`）。
- 各画面の上部は `TopAppBar`（見出しは下表）。下部タブを隠す画面は左に戻るボタン（`contentDescription`「戻る」）。
- スナックバーは `ShelfScanApp` の `SnackbarHostState` 1 つで出し、画面を移った後も表示が続くようにする。

### 本棚（`BooksRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | 本棚 |
| 検索欄 | `OutlinedTextField`。プレースホルダー「書名・著者・出版社で検索」、1 行、先頭に検索アイコン。入力のたびに絞り込む（300ms の debounce。ボタンは無い） |
| 一覧 | `LazyColumn` に 1 冊 1 行の `ListItem`: 先頭に表紙（48×68dp、`ContentScale.Crop`。無ければ同じ大きさの `surfaceVariant` の箱）、見出しに `displayTitle`、補足に著者。行のタップで詳細へ |
| 0 件 | 「蔵書がありません。」（検索で該当なしも同じ） |
| FAB | `ExtendedFloatingActionButton`（追加アイコン +「手入力で登録」）→ `BookNewRoute()` |

### 詳細（`BookDetailRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | `displayTitle` |
| 表紙 | 上部中央に幅 160dp・縦横比 5:7（無ければ同じ大きさの `surfaceVariant` の箱） |
| 項目 | ISBN・書名・巻数・著者・出版社・出版日・取得元 を「ラベル / 値」で縦に並べる。値が無い項目は「—」。取得元は `manual`=手入力、`ndl`=国立国会図書館サーチ、`google`=Google Books |
| ボタン | 「編集」（`OutlinedButton`）→ `BookEditRoute`、「削除」（`TextButton`、文字色は `error`） |
| 削除の確認 | `AlertDialog`「削除しますか？」、確定「削除」・取り消し「キャンセル」。削除したら本棚へ戻り、スナックバー「削除しました: <書名>」 |

### 手入力で登録 / 編集（`BookNewRoute` / `BookEditRoute`）

| 要素 | 内容 |
|---|---|
| 見出し | 手入力で登録 / 編集 |
| 「ISBN で探す」 | 登録のときだけ、フォームの上に `TextButton`「ISBN で探す」→ 「ISBN で探す」タブへ |
| エラー | フォームの上に `errorContainer` 色の `Card` で `BookValidator` の文言を 1 行ずつ |
| 入力欄 | `OutlinedTextField`、ラベルは ISBN・書名・巻数・著者・出版社・出版日。ISBN は数字キーボード、出版日のプレースホルダー「YYYY / YYYY-MM / YYYY-MM-DD」。`BookNewRoute(isbn)` は ISBN の初期値にする |
| 表紙 | 選んだ画像（無ければ既存の表紙）を 72×102dp で表示し、横に「表紙を選ぶ」（Photo Picker。`PickVisualMedia` の `ImageOnly`）と、表紙があるときだけ「表紙を外す」 |
| ボタン | 「保存」（`Button`）と「キャンセル」（`TextButton`。前の画面へ戻る） |
| 保存後 | 登録: 詳細へ移り（登録画面は戻る履歴から外す）、スナックバー「登録しました: <書名>」。編集: 詳細へ戻り「更新しました: <書名>」 |

### ISBN で探す（`LookupRoute`）と結果カード

`docs/features.md`「画面」を参照。

### スキャン（`ScanRoute`）

`docs/features.md`「バーコードスキャン」を参照。

## テスト（`app/src/test/`。JUnit 4 + Robolectric）

- `Isbn`: ISBN-13（978 / 979）/ チェックディジット誤り / ISBN-10 → 13（末尾 `X` を含む。例: `080442957X` → `9780804429573`）/
  ハイフン・空白 / 桁数違い / 空・`null`。
- `BookValidator`: 上表の各文言 / 正常な入力でエラーなし / 空の項目が `null` になる。
- `BookDao`（`Room.inMemoryDatabaseBuilder`）: 新しい順 / 書名＋巻数・著者・出版社で引ける / `%` `_` を文字として扱う / `countByIsbn`。
- `CoverStore`: 形式・サイズの判定 / 差し替えと削除で古いファイルが消える。
- 画面（`createComposeRule`。状態を渡して描く関数を対象にする）: 本棚の 0 件表示と一覧 / 登録フォームのエラー表示 /
  詳細の「—」と取得元の表示 / 削除の確認ダイアログ。
- 遷移（`ShelfScanApp` を `TestNavHostController` で）: 下部タブ 3 つの切り替え / FAB で登録画面へ。
