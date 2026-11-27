# 入力画面のキーボード回避（IME の inset）の扱いが書かれていない

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: `adjustResize` と `imePadding()` を手順書・docs に書くか

## 何が起きたか

- `docs/spec.md` に、キーボードが出たときの入力欄・ボタンの扱いが無い。`MainActivity` は edge-to-edge
  （`issue-phase1-edge-to-edge.md`）。
- 今回は、マニフェストの `MainActivity` に `android:windowSoftInputMode="adjustResize"` を足し、
  「手入力で登録」のスクロールする `Column` に `consumeWindowInsets(innerPadding)` と `imePadding()` を付けた。
- Phase 3 の「ISBN で探す」の画面の書き方と、Phase 4 のエミュレータでの操作（キーボードがボタンに重なるか）に関わる。
- エミュレータでは確かめていない（Phase 2 の対象外）。付けない場合の表示も確かめていない。

## 選択肢

1. `docs/spec.md`「画面と遷移」に「入力欄のある画面はキーボードに隠れないようスクロールでき、`imePadding()` を付ける。
   `MainActivity` は `adjustResize`」を足す（推奨。Phase 4 で表示を確かめる）
2. 今のままにして、生成のたびの判断に任せる
