# Phase 2: 画面遷移・Room・テスト基盤・`bin/ci`

下部タブと遷移の骨組み、`books` テーブル、`AppContainer`、`Isbn` とそのテストを作り、`bin/ci` を通す。

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/spec.md`（「パッケージ構成」「データ」の `books`・`BookDao`・`Isbn`、「画面と遷移」の表と箇条書き、「テスト」）、
`docs/setup.md`（「`app/build.gradle.kts`」の `testOptions`・`room`・依存の「DB」「テスト」）。

## 実行手順

1. 依存の「DB」「テスト」と `ksp`・`room` プラグイン、`testOptions` の設定を足す。
2. `data/`: `Book`、`BookDao`、`AppDatabase`、`BookRepository`。`domain/`: `Isbn`、`MetadataSource`。
   `AppContainer` に `AppDatabase` と `BookRepository` を持たせる。
3. `ui/Routes.kt` に 5 つのルート、`ShelfScanApp` に下部タブ・`NavHost`・`SnackbarHost`。
   本棚・スキャン・ISBN で探すの各タブは見出しだけの仮の画面にする（本棚は「蔵書がありません。」も出す）。
   詳細・登録のルートは「（Phase 3 で作る）」とだけ出す仮の画面にする。
4. テスト: `Isbn`（`docs/spec.md`「テスト」の項目）。
5. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] `app/schemas/` に `AppDatabase` のスキーマ（version 1）があり、カラムが `docs/spec.md` の `books` の表と一致
- [ ] `ui/Routes.kt` のルートが `docs/spec.md` の表と一致

## やらないこと

蔵書の登録・詳細（Phase 3）、外部 API（Phase 4）、カメラ（Phase 5）、エミュレータでの確認（Phase 5 でまとめて行う）。
