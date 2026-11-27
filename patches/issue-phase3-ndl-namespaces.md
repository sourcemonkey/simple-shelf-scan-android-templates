# NDL の RSS の名前空間 URI が docs に無い

- フェーズ: 3
- 状態: 未解決
- 決めてほしいこと: `dc`・`dcterms`・`dcndl` の名前空間 URI を `docs/features.md` に書くか

## 何が起きたか

- `docs/features.md` は、XML の要素を `getElementsByTagNameNS(名前空間 URI, ローカル名)` で引くよう指定し、
  要素名を `dc:title`・`dcndl:volume`・`dc:creator`・`dc:publisher`・`dcterms:issued` と書いているが、URI は書いていない。
- 今回はモデルの知識で次の値を埋めた。`item` は名前空間なし。
  - `dc` = `http://purl.org/dc/elements/1.1/`
  - `dcterms` = `http://purl.org/dc/terms/`
  - `dcndl` = `http://ndl.go.jp/dcndl/terms/`
- テストの応答サンプルも同じ生成で手書きするので、URI が実際の応答と違っていてもテストと `bin/ci` は通る。
  その場合は、本番で NDL の結果が常に「該当なし」になる（`dc:title` が引けない）か、巻数などが欠ける。
- 実際の API は呼んでおらず、上の値が実際の応答と一致することは確かめていない。
- 併せて、`docs/features.md` に無い次の扱いを自分で決めた: ルート要素が `rss` でない応答は「失敗」、
  最初の `item` に `dc:title` が無ければ「該当なし」。

## 選択肢

1. 実際の応答で確かめたうえで、`docs/features.md` の取得元の表の近くに 3 つの URI を書く（推奨）
2. 今のままにして、Phase 4 の後の確認（実際の ISBN で「ISBN で探す」を使い、取得元が「国立国会図書館サーチ」になるか）で確かめる
