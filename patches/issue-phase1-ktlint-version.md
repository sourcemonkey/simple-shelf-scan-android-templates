# toml の `ktlint` の版を `app/build.gradle.kts` で使う指示が無い

- フェーズ: 1
- 状態: 未解決
- 決めてほしいこと: `ktlint { version = libs.versions.ktlint.get() }` を `docs/setup.md` の表に足すか

## 何が起きたか

- `gradle/libs.versions.toml` に `ktlint = "1.8.0"`（ktlint 本体の版）があるが、`[libraries]`・`[plugins]` から参照されていない。
- `docs/setup.md`「`app/build.gradle.kts`」の表に `ktlint { }` の項目が無い。書かないと、本体の版は
  Gradle プラグイン（`ktlintGradle = "14.2.0"`）の既定になり、整形・検査の結果が変わりうる。
- 今回は `ktlint { version = libs.versions.ktlint.get() }` を書いた。`./gradlew ktlintCheck` は終了コード 0。
  書かない場合の結果は確かめていない。

## 選択肢

1. `docs/setup.md` の表に `ktlint` の行（`version = libs.versions.ktlint.get()`）を足す（推奨）
2. プラグインの既定の版を使うことにして、toml の `ktlint` を消す
