# `verify.md` の `git status` の確認が、`app/` が未追跡の間は何も検出できない

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: `my-app/.claude/commands/verify.md` の手順 2 のコマンドを `-uall` 付きに変えるか

## 何が起きたか

手順 2「`git status --short -- .` に `local.properties`・`build/`・`.gradle/` が出ていない」を実行すると、出力は次の 1 行だけだった。

```
?? app/
```

未追跡のディレクトリは 1 行にまとめられるので、`app/` の中に除外されていないファイルがあっても出力に現れず、この項目は常に満たされる。
`git status --short -uall -- .` で個々のファイルを出して、`local.properties`・`build/`・`.gradle/` が無いことを確かめた。

Phase 3・4 のトライアルでも `app/` は未追跡で、同じく `-uall` を付けて確かめた。

## 選択肢

1. 手順 2 のコマンドを `git status --short -uall -- .` にする（推奨）
2. 対応しない（`app/` を追跡している利用者のリポジトリでは、新しいディレクトリの下を除いて個々のファイルが出る）
