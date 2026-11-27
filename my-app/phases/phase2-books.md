# Phase 2: Room・画面遷移・蔵書の手入力登録・一覧・詳細・削除

`books` テーブルと `AppContainer`、下部タブと遷移、本棚・詳細・手入力で登録の画面を作り、`bin/ci` を通す。

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/spec.md`（全体）、`docs/setup.md`（「`app/build.gradle.kts`」の `testOptions`・`room`・依存の「DB」「画像」「テスト」）。

## 実行手順

1. 依存の「DB」「テスト」と「画像」の `coil-compose`（`coil-network-okhttp` は Phase 3）、`ksp`・`room` プラグイン、`testOptions` の設定を足す。
2. `data/`: `Book`、`BookDao`、`AppDatabase`、`BookRepository`（登録・削除）。`domain/`: `Isbn`、`MetadataSource`、`BookInput`・`BookValidator`。
   `AppContainer` に `AppDatabase` と `BookRepository` を持たせる。
3. `ui/Routes.kt` に 5 つのルート、`ShelfScanApp` に下部タブ・`NavHost`・`SnackbarHost`。
4. 本棚・詳細・手入力で登録の画面と ViewModel。文言は `strings.xml`。
   スキャン・ISBN で探すの各タブは見出しだけの仮の画面にする（登録画面の「ISBN で探す」の遷移先はこの仮の画面）。
   表紙は `coverUrl` があれば Coil で出す（URL の読み込みは Phase 3 で `coil-network-okhttp` を足すまで出ない）。
5. テスト: `Isbn`・`BookValidator`（`docs/spec.md`「テスト」の項目）。
6. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] `app/schemas/` に `AppDatabase` のスキーマ（version 1）があり、カラムが `docs/spec.md` の `books` の表と一致
- [ ] `ui/Routes.kt` のルートが `docs/spec.md` の表と一致
- [ ] `docs/spec.md` の画面の文言が `strings.xml` にあり、Composable に日本語を直書きしていない

## やらないこと

外部 API・「ISBN で探す」の画面（Phase 3）、カメラ（Phase 4）、エミュレータでの確認（Phase 4 でまとめて行う）。
