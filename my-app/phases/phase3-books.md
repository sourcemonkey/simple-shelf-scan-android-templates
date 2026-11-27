# Phase 3: 蔵書の手入力登録・一覧・詳細・削除

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/spec.md`（「データ」の入力の検査、「画面と遷移」の本棚・詳細・手入力で登録、「テスト」）。

## 実行手順

1. 依存の「画像」の `coil-compose` を足す（`coil-network-okhttp` は Phase 4）。
2. `domain/BookInput`・`BookValidator`。`BookRepository` に登録・削除。
3. 本棚・詳細・手入力で登録の画面と ViewModel（Phase 2 の仮の画面を置き換える）。文言は `strings.xml`。
   登録画面の「ISBN で探す」もここで足す（遷移先は Phase 2 の仮の画面のまま）。
   表紙は `coverUrl` があれば Coil で出す（URL の読み込みは Phase 4 で `coil-network-okhttp` を足すまで出ない）。
4. テスト: `BookValidator`（`docs/spec.md`「テスト」）。
5. `./gradlew ktlintFormat` → `bin/ci`。終了コード 0 になるまで直す。

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] `docs/spec.md` の画面の文言が `strings.xml` にあり、Composable に日本語を直書きしていない

## やらないこと

外部 API・「ISBN で探す」の画面（Phase 4）、カメラ（Phase 5）、エミュレータでの確認（Phase 5 でまとめて行う）。
