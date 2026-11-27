# Phase 2: 画面遷移・Room・テスト基盤・`bin/ci`

下部タブと遷移の骨組み、`books` テーブル、`AppContainer`、テストの基盤を作り、`bin/ci` を通す。

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/spec.md`（「パッケージ構成」「データ」の `books` と `BookDao`、「画面と遷移」の表と箇条書き、「テスト」）、
`docs/setup.md`（「`app/build.gradle.kts`」の `testOptions`・`room`・依存の「DB」「テスト」）。

## 実行手順

1. 依存の「DB」「テスト」と `ksp`・`room` プラグインの設定を足す。
2. `data/`: `Book`（`displayTitle` を含む）、`BookDao`、`AppDatabase`、`BookRepository`（検索語のエスケープを含む）。
   `domain/MetadataSource`。`AppContainer` に `AppDatabase` と `BookRepository` を持たせる。
3. `ui/Routes.kt` に 6 つのルート、`ShelfScanApp` に下部タブ・`NavHost`・`SnackbarHost`。
   本棚・スキャン・ISBN で探すの各タブは見出しだけの仮の画面にする（本棚は「蔵書がありません。」も出す）。
   詳細・登録・編集のルートは「（Phase 3 で作る）」とだけ出す仮の画面にする。
4. テスト: `BookDao`（`docs/spec.md`「テスト」の項目）と、遷移（下部タブ 3 つの切り替え）。
   Robolectric が compileSdk 37 に対応していなければ、`app/src/test/resources/robolectric.properties` に
   対応する最大の `sdk=` を書く（報告に書く）。
5. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。
6. エミュレータで確かめる: `bin/emulator.sh start` → `install` → `launch` → `bin/emulator.sh tap "スキャン"` →
   `dump` に見出し「スキャン」→ `tap "ISBN で探す"` → `dump` に見出し「ISBN で探す」→ `tap "本棚"` → `dump` に「蔵書がありません。」。
   `logcat` が空であること。`bin/emulator.sh stop`。

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] `app/schemas/` に `AppDatabase` のスキーマ（version 1）があり、カラム・インデックスが `docs/spec.md` の `books` の表と一致
- [ ] `ui/Routes.kt` のルートが `docs/spec.md` の表と一致
- [ ] エミュレータで下部タブ 3 つを切り替えられる

## やらないこと

蔵書の登録・詳細・表紙（Phase 3）、外部 API（Phase 4）、カメラ（Phase 5）。
