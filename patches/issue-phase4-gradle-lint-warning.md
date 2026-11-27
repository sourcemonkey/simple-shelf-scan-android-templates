# Android Lint が Gradle の新しいパッチ版を警告する

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: Gradle を 9.9.3 に上げるか

## 何が起きたか

`bin/ci` は終了コード 0 だが、`app/build/reports/lint-results-debug.sarif` に次の warning がある。

```
AndroidGradlePluginVersion: A newer version of Gradle than 9.9.2 is available: 9.9.3
```

（もう 1 件の `ObsoleteSdkInt` は `issue-phase1-launcher-icon-lint.md` の対象。）

## 選択肢

1. 次に版を上げるときにまとめて 9.9.3 にする（推奨。版を上げると Phase 1〜4 の確認が要る）
2. すぐに上げる
