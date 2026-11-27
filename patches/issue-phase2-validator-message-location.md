# `BookValidator` が返すものと、文言を `strings.xml` に置くルールが二通りに読める

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: `BookValidator` の戻り値を、文言の文字列にするか、文字列リソースを指す値にするか

## 何が起きたか
- `docs/spec.md`「入力の検査」は「エラーの文言のリストを返す」。そのまま読むと `domain/` に日本語の文字列を持つ。
- `CLAUDE.md` は「画面の文言は `res/values/strings.xml`」、Phase 2 の完了基準は「`docs/spec.md` の画面の文言が `strings.xml` にあり」。
  JVM のテストで動く `BookValidator` は `Context` を持たないので、文字列そのものは返せない。

後者に取り、`enum class BookError(@StringRes val messageRes: Int)` のリストを返して、画面で `stringResource` に変えた。
テストは `BookError` の値を比べる（文言そのものは検査していない）。

あわせて、入力から `Book` への変換（前後の空白の除去・空は `null`・ISBN の正規化）は `BookInput.toBook(createdAt)` に置いた。

## 選択肢
1. `docs/spec.md` を「エラーの種類（`strings.xml` の文言を指す値）のリストを返す」に直す（推奨）。
2. `BookValidator` に日本語の文字列を持たせると決め、`strings.xml` のルールの例外として書く。
