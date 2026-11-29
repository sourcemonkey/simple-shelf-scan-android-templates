# Phase 2: Room・画面遷移・蔵書の手入力登録・一覧・詳細・削除

`books` テーブルと `AppContainer`、下部タブと遷移、本棚・詳細・手入力で登録の画面を作り、`bin/ci` を通す。

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/spec.md`（全体。ただし「ISBN で探す」「スキャン」の画面は Phase 3・4）、`docs/setup.md`（依存の「DB」「画像」「テスト」）。

## 実行手順

1. 依存の「DB」、「テスト」の `junit`・`kotlinx-coroutines-test`（`okhttp-mockwebserver` は Phase 3）、「画像」の `coil-compose`
   （`coil-network-okhttp` は Phase 3）を足す（プラグインと設定は Phase 1 で入れてある）。
   ルートの `@Serializable` は推移的な依存の `kotlinx-serialization-core` で足りる（`kotlinx-serialization-json` は Phase 3）。
2. `data/`: `Book`、`BookDao`、`AppDatabase`、`BookRepository`（登録・削除）。`domain/`: `Isbn`、`MetadataSource`、`BookInput`・`BookValidator`。
   `AppContainer` に `AppDatabase` と `BookRepository` を持たせる。
3. `ui/Routes.kt` に `BooksRoute`・`BookDetailRoute`・`BookNewRoute`、`ShelfScanApp` に下部タブ・`NavHost`・`SnackbarHost`。
   下部タブはこの時点では「本棚」だけ（タブの並びをリストで持ち、Phase 3・4 で足す。まだ無い画面のタブは出さずに詰める）。`LookupRoute`・`ScanRoute` は作らない。
4. 本棚（Phase 1 の `BooksScreen` に一覧を足す。FAB は `ShelfScanApp` の `Scaffold` に置く）・詳細・手入力で登録の画面と ViewModel。文言は `strings.xml`。登録画面の「ISBN で探す」ボタンは Phase 3 で足す。
   表紙は `coverUrl` があれば Coil で出す（URL の読み込みは Phase 3 で `coil-network-okhttp` を足すまで出ない）。
5. テスト: `Isbn`・`BookValidator`・`BookInput.toBook`（`docs/spec.md`「テスト」の項目）。
6. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] `app/schemas/` に `AppDatabase` のスキーマ（version 1）があり、カラムが `docs/spec.md` の `books` の表と一致
- [ ] `ui/Routes.kt` の 3 つのルートが `docs/spec.md` の表と一致
- [ ] このフェーズで作る画面・要素の `docs/spec.md` の文言が `strings.xml` にあり、Composable に日本語を直書きしていない

## やらないこと

外部 API・「ISBN で探す」の画面とルート（Phase 3）、スキャンの画面とルート・カメラ（Phase 4）、エミュレータでの確認（Phase 4 でまとめて行う）。
