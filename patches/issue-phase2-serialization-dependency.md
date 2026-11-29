# Phase 2 の型安全なルートに使う serialization の依存が手順に無い

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: Phase 2 で `kotlinx-serialization-json` を足すか、推移的な依存のままにするか

## 何が起きたか
Phase 2 で作る `ui/Routes.kt` は `@Serializable` を使うが、`phases/phase2-books.md` の手順 1 が足す依存（DB・テストの一部・`coil-compose`）に
serialization のライブラリは無い。`docs/setup.md`「依存」では `kotlinx-serialization-json` は「HTTP・JSON」の行にある。
手順どおり足さずに進め、`bin/ci` は通った。`debugCompileClasspath` の `kotlinx-serialization-core:1.7.3` は
`navigation-compose`・`lifecycle-viewmodel-compose` などの推移的な依存で入っている。

## 選択肢
1. 手順 1 に `kotlinx-serialization-json` を足し、Phase 3 の分から外す（版が toml の管理になる）
2. 現状のままにする（ビルドは通る。推奨。Phase 3 で「HTTP・JSON」を足すと直接の依存になる）
