# ML Kit を入れると送信基盤が含まれ、「外部への通信は書誌情報の取得だけ」と言い切れない

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: `CLAUDE.md` の「外部への通信は書誌情報の取得だけ」を書き換えるか

## 何が起きたか

- `mlkit-barcode-scanning` を足した後のマージ後のマニフェストに、`ACCESS_NETWORK_STATE` と
  `com.google.android.datatransport`（`TransportBackendDiscovery`・`CctBackendFactory` など）がある。
- ML Kit は利用状況の指標を Google へ送ることがある、というのは実行モデルの知識で、今回は公式の記述も実際の通信も確かめていない。
- 生成した README は「アプリのコードが行う外部への通信は…」と、範囲を限って書いた。

## 選択肢

1. ML Kit の公式のデータ開示を確かめ、送信があれば `my-app/CLAUDE.md` の冒頭に「ライブラリ（ML Kit）の通信は別」と書く（推奨）
2. 送信基盤を外す方法を調べて `docs/setup.md` に指定する
3. 今のままにする
