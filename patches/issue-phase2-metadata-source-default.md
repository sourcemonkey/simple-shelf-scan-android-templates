# `metadata_source` の「既定 `manual`」が DB の DEFAULT か Kotlin の既定値かが決まらない

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: `books.metadata_source` の既定値を、DB スキーマの `DEFAULT 'manual'` にも持たせるか

## 何が起きたか

`docs/spec.md`「`books`」の表は `metadata_source` の制約を「必須・既定 `manual`」とする。
Room では、`Book` のプロパティの既定値（`= "manual"`）だけだとスキーマに DEFAULT が入らず、`@ColumnInfo(defaultValue = "manual")` を付けると入る。
どちらでも完了基準の「カラムが表と一致」は満たせるが、`app/schemas/` の `createSql` と `identityHash` が変わる。
片方で作った DB のある端末に、もう片方で作った版を version 1 のまま上書きすると、Room の整合性の検査に通らない。

今回の生成では両方を付けた（`1.json` は `` `metadata_source` TEXT NOT NULL DEFAULT 'manual' ``）。

## 選択肢

1. `docs/spec.md` に「`@ColumnInfo(defaultValue = "manual")` と Kotlin の既定値の両方を付ける」と書く（推奨。表の「既定」がスキーマにも現れる）
2. Kotlin の既定値だけにすると書き、表の「既定 `manual`」がスキーマの DEFAULT を指さないことを明記する
