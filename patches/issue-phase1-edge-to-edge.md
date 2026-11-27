# `MainActivity` で `enableEdgeToEdge()` を呼ぶかが決まっていない

- フェーズ: 1
- 状態: 未解決
- 決めてほしいこと: `MainActivity` の `enableEdgeToEdge()` と、起動直後のウィンドウ用 XML テーマを手順書・docs に書くか

## 何が起きたか

- `docs/spec.md`「パッケージ構成」は `MainActivity` を「`setContent` で `ShelfScanApp` を出すだけ」とし、`enableEdgeToEdge()` に触れていない。
  「呼ばない」とも「システムバーの設定は別」とも読める。
- 今回は `enableEdgeToEdge()` を呼んだ。システムバーのアイコン色をライト / ダークに合わせる目的。
  呼ばない場合の表示は確かめていない。
- マニフェストのテーマは手順書に名前も親も無い。依存を足さずに済む形として `Theme.ShelfScan` を作り、
  `values/` は `android:Theme.Material.Light.NoActionBar`、`values-night/` は `android:Theme.Material.NoActionBar` を親にした。
- エミュレータで確かめたのはライトの表示だけ（ステータスバーのアイコンは読めた）。ダークは未確認。

## 選択肢

1. `docs/spec.md` の `MainActivity` を「`enableEdgeToEdge()` を呼び、`setContent` で `ShelfScanApp` を出すだけ」にし、
   XML テーマの親を `docs/setup.md` に書く（推奨）
2. 今のままにして、生成のたびの判断に任せる
