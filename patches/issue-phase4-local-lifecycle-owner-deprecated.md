# ScanScreen の LocalLifecycleOwner が非推奨の import になる

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: `docs/features.md`「バーコードスキャン」に正しい import を 1 行書くか

## 何が起きたか
`LocalLifecycleOwner` を `androidx.compose.ui.platform` から import して `bin/ci` を通すと、次の警告が出た。

```
w: .../ui/scan/ScanScreen.kt:69:26 'val LocalLifecycleOwner: ProvidableCompositionLocal<LifecycleOwner>' is deprecated. Moved to lifecycle-runtime-compose library in androidx.lifecycle.compose package.
```

`androidx.lifecycle.compose.LocalLifecycleOwner` に直して解消した（エラーではなく警告。`bin/ci` は通る）。
docs に import 元の指定が無く、既定では非推奨の側を選びやすい。

## 選択肢
1. `docs/features.md`「ライブラリ」に「`LocalLifecycleOwner` は `androidx.lifecycle.compose` から import する」と 1 行足す（推奨）
2. 書かない（警告は残るが動く）
