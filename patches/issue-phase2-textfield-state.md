# 入力欄の値を `StateFlow` で持つときの受け取り方が docs に無い

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: 入力欄の状態の持ち方を `docs/spec.md` で指定するか

## 何が起きたか
`my-app/docs/spec.md`「パッケージ構成」は、画面の状態を ViewModel の `StateFlow<…UiState>` で持ち、
`collectAsStateWithLifecycle()` で読むと定めている。入力欄の値についての例外は書かれていない。

`value: String` 版の `OutlinedTextField` は、値の反映が遅れるとカーソル位置や日本語の変換中の文字が崩れることがある。
このため手入力で登録の画面では、独自の判断で `collectAsStateWithLifecycle(context = Dispatchers.Main.immediate)` にした。

- 崩れること自体と、この指定で防げることは、このフェーズでは確かめていない（エミュレータでの確認は Phase 4。`bin/emulator.sh type` は ASCII だけ）。
- Phase 3 の「ISBN で探す」にも入力欄があり、持ち方が画面ごとに分かれる可能性がある。
- Phase 3 の「ISBN で探す」は、手入力で登録の画面に合わせて同じ指定にした。崩れないことは、このフェーズでも確かめていない。

## 選択肢
1. `docs/spec.md` に「入力欄のある画面は `collectAsStateWithLifecycle(context = Dispatchers.Main.immediate)` で受け取る」と書き、
   実機で日本語入力を確かめる（推奨。変更が小さい）
2. 入力欄の値は `TextFieldState`（`state` を取る版の入力欄）で持つと定める
3. 指定せず、実機で不具合が出たら扱う
