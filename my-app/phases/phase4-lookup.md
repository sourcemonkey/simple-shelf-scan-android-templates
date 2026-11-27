# Phase 4: 書誌情報の取得

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/features.md`（「書誌情報の取得」全体）、`docs/setup.md`（「Google Books API キー」、依存の「HTTP・JSON」「画像」）、
`docs/spec.md`（「画面と遷移」の登録画面の「ISBN で探す」）。

## 実行手順

1. 依存の `okhttp`・`kotlinx-serialization-json`・`coil-network-okhttp` と `kotlin.serialization` プラグインを足す。
   `AndroidManifest.xml` に `INTERNET` 権限。`app/build.gradle.kts` に API キーの読み込みと `buildConfigField`（`docs/setup.md` のコード）。
2. `lookup/` に `NdlSearchClient`、`GoogleBooksClient`、`AndroidKeyHeaders`、`BibliographicLookup`、`CoverDownloader`、`BookRegistration`。
   `AppContainer` に `OkHttpClient` とこれらを持たせる（本番のベース URL はここで渡す）。
3. テスト用の応答サンプル（`docs/features.md`「テスト」）。ネットワークに接続できる場合に限り、
   実在の ISBN 1 件で NDL を `curl` で 1 回呼び、実際の応答の構造をサンプルに反映する
   （429・タイムアウトなら再試行せず手で書く）。Google Books は API キーをコマンドに出さないため呼ばず、
   `docs/features.md` の表の項目どおりに手で書く。
4. 「ISBN で探す」の画面と ViewModel、`LookupResultCard`（`cancelable` と「キャンセルする」もここで作る）。
   登録画面に「ISBN で探す」を足す。
5. テスト（`docs/features.md`「書誌情報の取得」の「テスト」の観点すべて）。
6. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。
7. エミュレータで 1 回だけ確かめる（ネットワークに接続できる場合のみ）: `./gradlew assembleDebug`（API キーはキーチェーンにあれば入る）→
   `bin/emulator.sh start` → `install` → `launch` → `tap "ISBN で探す"`（下部タブ）→ 入力欄をタップして `type "9784101010014"` →
   `tap "探す"` → 数秒待って `dump` に書名（または「見つかりませんでした」「書誌情報を取得できませんでした。…」）が出ること。
   書名が出れば `tap "登録"` →「登録しました: <書名>」→ 本棚タブに 1 冊。
   書名が出なければ `bin/emulator.sh logcat` と `adb -e logcat -d -s ShelfScan:W` の行を報告に写す（429・タイムアウトなら不合格にしない。解析失敗なら直す）。
   接続できなければ報告に書いて飛ばす。終わったら `bin/emulator.sh reset-app`・`bin/emulator.sh stop`。

## 完了基準

- [ ] `docs/features.md` の `lookup/` のクラスがあり、HTTP は OkHttp だけで行っている（Retrofit などを足していない）
- [ ] テストで外部に接続していない（クライアントはすべて MockWebServer に向いている）
- [ ] `bin/ci` が終了コード 0（`GOOGLE_BOOKS_API_KEY` が空でも通る）
- [ ] API キーの値がリポジトリ内のファイル・ログ・報告に出ていない

## やらないこと

スキャン画面・カメラ（Phase 5）。
