# ヘッドレスで brace 展開の mkdir が拒否される（ツールの制約の表に無い）

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: `prompts/trial-phase.md`「ツールの制約」に brace 展開の行を足すか

## 何が起きたか
`mkdir -p .../data .../domain` を `{data,domain,ui/books}` の brace 展開で書いたところ、`Brace expansion` で拒否された。
パスを個別に並べた `mkdir -p` で回避できた。
また `cd app/src/main && cat ...` の `cd` がセッションに残り、以降の相対パスがずれた（絶対パスで `cd` して復帰）。

## 選択肢
1. 表に「`{a,b}` の brace 展開 → パスを個別に並べる」と「`cd` は次の呼び出しにも残る。`my-app/` 以外へ `cd` しない」を足す（推奨）
2. 足さない
