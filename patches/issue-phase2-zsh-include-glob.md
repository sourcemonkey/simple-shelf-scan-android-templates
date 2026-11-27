# `grep --include=*.kt` を引用符なしで打つと zsh で失敗する

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: `prompts/trial-phase.md`「ツールの制約」に追記するか

## 何が起きたか
完了基準「Composable に日本語を直書きしていない」の確認で、
`grep -rnP --include=*.kt '"…"' app/src/main/java` を実行すると、grep が動く前に失敗した。

```
(eval):1: no matches found: --include=*.kt
```

`--include` を外して `grep -rnP '[^\x00-\x7F]' app/src/main/java/com/example/shelfscan/ui` などで確かめた。
権限で拒否されたコマンドは無かった。

## 選択肢
1. 「ツールの制約」の表に「引用符の無い `*`（`--include=*.kt`）→ `--include='*.kt'`」を足す。
2. 何もしない（推奨。1 回打ち直せば済む）。
