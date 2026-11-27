# 一覧の `ListItem` を `headlineContent` で書くと非推奨の警告が出る

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: 非推奨でない `ListItem` のオーバーロードを使うことを `docs/spec.md` に書くか

## 何が起きたか

`docs/spec.md`「本棚」の「`ListItem`: …見出しに書名、補足に著者」を `headlineContent` で書くと、`bin/ci` は終了コード 0 のまま
`:app:compileDebugKotlin` が警告を出した。

```
'fun ListItem(headlineContent: ComposableFunction0<Unit>, modifier: Modifier = ..., overlineContent: ComposableFunction0<Unit>? = ..., supportingContent: ComposableFunction0<Unit>? = ..., leadingContent: ComposableFunction0<Unit>? = ..., trailingContent: ComposableFunction0<Unit>? = ..., colors: ListItemColors = ..., tonalElevation: Dp = ..., shadowElevation: Dp = ...): Unit' is deprecated. Use the overload where `headlineContent` is now a trailing `content` lambda.
```

今回は見出しを末尾の `content` ラムダで渡す形に直した。直した後の `bin/ci` は終了コード 0。画面の表示は確かめていない。

## 選択肢

1. `docs/spec.md`「本棚」に「見出しは末尾の `content` ラムダで渡す」を足す（推奨）
2. 今のままにする（`bin/ci` は通るので、警告が残るかは生成のたびに変わる）
