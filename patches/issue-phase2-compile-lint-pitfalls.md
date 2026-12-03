# Phase 2 の初回ビルド・lint・ktlint で出る 3 つの定番エラーを docs で先回りするか

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: 下の 3 件を `docs/spec.md` / `phases/phase2-books.md` に 1 行ずつ足すか（足すならどこか）

## 何が起きたか

いずれも自力で直して `bin/ci` は通った。docs に記述が無いため、毎回同じ試行錯誤が起きる見込み。

1. **テスト関数名**: 日本語の関数名（`fun 書名が空白だけならエラー()`）にすると ktlintFormat が失敗する。
   `Function name should start with a lowercase letter (except factory methods) and use camel case (cannot be auto-corrected)`。
   `docs/spec.md`「テスト」は関数名の書き方に触れていない。英語の camelCase に直して通した。
2. **ViewModel ファクトリのヘルパー**: `viewModelFactory { initializer { create(container) } }` を
   `private fun <T : ViewModel> factory(...)` に包むと `Cannot use 'T' as reified type parameter. Use a class instead.`
   （`TYPE_PARAMETER_AS_REIFIED`）。`private inline fun <reified T : ViewModel> factory(..., crossinline create: ...)` にして通した。
3. **スナックバー文言の取得**: 画面外のコールバックで `LocalContext.current.getString(...)` を呼ぶと lint エラー
   `Querying resource values using LocalContext.current is not configuration-aware ... [LocalContextGetResourceValueCall]`（`bin/ci` が落ちる）。
   `LocalResources.current.getString(...)` に替えて通した。

参考: `lintDebug` の警告 `MonochromeLauncherIcon`（`mipmap-anydpi/ic_launcher.xml` に monochrome タグが無い）は Phase 1 の成果物の話で、`bin/ci` は落とさない。

## 選択肢

1. `docs/spec.md`「テスト」に「テスト関数名は英語の camelCase（ktlint が日本語名を許さない）」、
   `パッケージ構成` の ViewModel の項に `inline reified` のヒント、「画面と遷移」に「スナックバーの文言は `LocalResources.current` で取る」を足す（推奨。実行結果が変わる注記）
2. 何も足さない（モデルが毎回自力で直す。コストは `bin/ci` 1〜2 回分）
