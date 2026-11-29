# Google Books の `authors` の連結方法が、Phase 3 で読むよう指定された箇所に無い

- フェーズ: 3
- 状態: 未解決
- 決めてほしいこと: Google Books の複数の著者の連結方法を `docs/features.md` の表に書くか

## 何が起きたか
`docs/features.md`「書誌情報の取得」の表は、NDL の行には「`、` で連結」とあるが、Google Books の行は `authors`（配列）とだけある。
連結の規則は `docs/spec.md`「データ」の `books` の表（「複数は `、` で連結」）にあるが、
`phases/phase3-lookup.md`「読む docs」が指定する `spec.md` の節に「データ」は含まれない。
テストの観点にも Google の複数著者は挙がっていない。値は `books.authors` に保存される。

今回は `spec.md` を全文読んだので、`、` で連結した。

## 選択肢
1. `docs/features.md` の表の Google Books の行を「`authors`（`、` で連結）」にする（推奨）
2. `phases/phase3-lookup.md`「読む docs」の `spec.md` に「データ」を足す
