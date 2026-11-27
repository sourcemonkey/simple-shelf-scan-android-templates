# `User-Agent: ShelfScan` を表紙の取得（Coil）にも付けるかが二通りに読める

- フェーズ: 3
- 状態: 未解決
- 決めてほしいこと: `User-Agent` を書誌のリクエストだけに付けるか、共有の `OkHttpClient` 全体に付けるか

## 何が起きたか
`docs/features.md` の同じ項目に「`AppContainer` の 1 つを共有。Coil もこれを使う」と「ヘッダーに `User-Agent: ShelfScan` を付ける」が並ぶ。

書誌のリクエストだけに取り、2 つのクライアントが使う共通の関数でヘッダーを付けた（MockWebServer のテストで確認できる）。
Coil の表紙のリクエストには付かない。

## 選択肢
1. 「書誌情報のリクエストには `User-Agent: ShelfScan` を付ける」と対象を書く（推奨）。
2. 共有の `OkHttpClient` にインターセプターで付けると書く。
