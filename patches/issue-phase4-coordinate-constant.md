# `COORDINATE_SYSTEM_VIEW_REFERENCED` はどのクラスの定数かで非推奨の警告が出る

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: `docs/features.md` の定数名にクラス名を付けるか

## 何が起きたか

`docs/features.md`「ライブラリ」は「解析の座標系は `COORDINATE_SYSTEM_VIEW_REFERENCED`」とだけ書いている。
`CameraController` の定数を使うと、コンパイルで次の警告が出た。

```
w: .../ui/scan/BarcodeCamera.kt:45:61 'static field COORDINATE_SYSTEM_VIEW_REFERENCED: Int' is deprecated. Deprecated in Java.
```

`ImageAnalysis.COORDINATE_SYSTEM_VIEW_REFERENCED`（`androidx.camera.core`）に変えると `bin/ci` が通り、この警告は出なかった。

## 選択肢

1. `docs/features.md` を `ImageAnalysis.COORDINATE_SYSTEM_VIEW_REFERENCED` にする（推奨）
2. 今のままにする
