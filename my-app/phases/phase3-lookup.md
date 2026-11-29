# Phase 3: 書誌情報の取得

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/features.md`（「書誌情報の取得」全体）、`docs/setup.md`（「Google Books API キー」、依存の「HTTP・JSON」「画像」「テスト」）、
`docs/spec.md`（「画面と遷移」の表と箇条書き、「手入力で登録」の「ISBN で探す」、「レイアウトの共通値」）。

## 実行手順

1. 依存の `okhttp`・`kotlinx-serialization-json`・`coil-network-okhttp` と、テストの `okhttp-mockwebserver` を足す。
   `AndroidManifest.xml` に `INTERNET` 権限。`app/build.gradle.kts` に API キーの読み込みと `buildConfigField`（`docs/setup.md` のコード）。
2. `lookup/` に `NdlSearchClient`、`GoogleBooksClient`、`BibliographicLookup`、`BookRegistration`。
   `AppContainer` に `OkHttpClient` とこれらを持たせる（本番のベース URL と API キーはここで渡す）。
3. テスト用の応答サンプル（`docs/features.md`「テスト」）を `docs/features.md` の表の項目どおりに手で書く（実際の API は呼ばない）。
4. 「ISBN で探す」の画面と ViewModel、`LookupResultCard`（`cancelable` と「キャンセルする」もここで作る）。
   `LookupRoute` と下部タブ「ISBN で探す」を足し、登録画面に「ISBN で探す」ボタンを足す。
5. テスト（`docs/features.md`「書誌情報の取得」の「テスト」の観点すべて）。
6. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。

## 完了基準

- [ ] `docs/features.md` の `lookup/` のクラスがあり、HTTP は OkHttp だけで行っている（Retrofit などを足していない）
- [ ] テストで外部に接続していない（クライアントはすべて MockWebServer に向いている）
- [ ] `bin/ci` が終了コード 0（`GOOGLE_BOOKS_API_KEY` が空でも通る）
- [ ] API キーの値が、Git で追跡する（追跡し得る）ファイル・ログ・報告に出ていない（`app/build/` などの無視されるビルド生成物は対象外）

## やらないこと

スキャン画面・カメラ（Phase 4）、エミュレータでの確認（Phase 4 でまとめて行う）。
