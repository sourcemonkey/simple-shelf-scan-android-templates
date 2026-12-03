# カメラ起動の成否の取り方が docs から一意に決まらない

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: `docs/features.md`「画面」の起動の記述に、起動の手順（`ProcessCameraProvider` の取得 → `hasCamera` → `bindToLifecycle`）を書き足すか

## 何が起きたか
`docs/features.md` は「`bindToLifecycle` が例外なく戻った時点を「起動後」とし、それまでの例外だけを「背面カメラが無い」「それ以外の失敗」にする」と書く。
ライブラリは `LifecycleCameraController` だが、`LifecycleCameraController.bindToLifecycle(owner)` は背面カメラが無くても例外を投げず、
`ExecutionException` に包まれる例外も出ない（`ProcessCameraProvider.getInstance(context).get()` の失敗が該当する）。
自分は次のように読んで実装した:

1. `ProcessCameraProvider.getInstance(context)` の完了を待つ（`ExecutionException` は原因の単純名を「カメラを使えません（…）」に出す）
2. `provider.hasCamera(DEFAULT_BACK_CAMERA)` が `false` なら「カメラが見つかりません」
3. `controller.bindToLifecycle(owner)` が戻ったら「起動後」

また最初の実装では、完了リスナーの中で Compose の `state`（`rememberUpdatedState`）を見て「起動中か」を判定したため、
future が即座に完了すると再コンポーズ前の古い状態（初期）を見て何もせず、状態表示が「カメラを起動しています…」のまま止まった
（`bin/emulator.sh wait 30 …` が `30 秒たっても出ませんでした`）。起動のたびに増やす世代カウンタで判定する形に直して通った。

## 選択肢
1. `docs/features.md` に上の手順 1〜3 を 1 行で書き足す（推奨。再現のぶれが減る）
2. 書かない（実装側の判断に任せる）
