# Phase 3: 蔵書の手入力 CRUD・表紙

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/spec.md`（「データ」の表紙・`Isbn`・入力の検査、「画面と遷移」の本棚・詳細・登録 / 編集、「テスト」）。

## 実行手順

1. 依存の「画像」の `coil-compose` を足す（`coil-network-okhttp` は Phase 4）。
2. `domain/Isbn`、`BookInput`・`BookValidator`、`data/CoverStore`。`BookRepository` に登録・更新・削除（表紙のファイルの後始末を含む）。
3. 本棚・詳細・登録 / 編集の画面と ViewModel（Phase 2 の仮の画面を置き換える）。文言は `strings.xml`。
   登録画面の「ISBN で探す」は Phase 4 で足す。
4. テスト: `docs/spec.md`「テスト」の `Isbn`・`BookValidator`・`CoverStore`・画面・遷移（FAB で登録画面へ）。
   画像のテスト用ファイルは `app/src/test/resources/covers/` に小さな JPEG / PNG と、形式違いのファイルを置く（テストのコードで生成してもよい）。
5. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。
6. エミュレータで確かめる（`bin/emulator.sh start` → `install` → `launch`）:
   - `tap "手入力で登録"` → `tap "書名"` → `type "Test Book"` → `tap "著者"` → `type "Tester"` → `tap "保存"` →
     `dump` に見出し「Test Book」と「登録しました: Test Book」
   - 戻るボタン（`tap "戻る"`）→ 本棚に「Test Book」がある → 検索欄に `type "Test"` で残り、`type "x"` を足すと「蔵書がありません。」
   - 詳細から「削除」→「削除」→ 本棚に戻り「削除しました: Test Book」
   - 書名を空のまま「保存」→「書名を入力してください」
   - `logcat` が空。`bin/emulator.sh reset-app` でデータを消し、`bin/emulator.sh stop`
   （表紙の選択は Photo Picker を操作できないので、エミュレータでは確かめない）

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] `docs/spec.md` の画面の文言が `strings.xml` にあり、Composable に日本語を直書きしていない
- [ ] エミュレータで登録 → 一覧 → 検索 → 削除が通る

## ユーザーが手で確認すること（報告に列挙する）

- 表紙を選んで登録・差し替え・外すができ、一覧と詳細に出ること（エミュレータか実機の Photo Picker で）

## やらないこと

外部 API・`/lookup`（Phase 4）、カメラ（Phase 5）。
