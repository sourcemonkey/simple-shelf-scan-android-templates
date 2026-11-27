# 画面ごとの `TopAppBar` と余白の持ち方が docs に無く、Phase 3・4 の画面の書き方が変わる

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: `Scaffold` の分担を `docs/spec.md` に書くか

## 何が起きたか
`docs/spec.md` は `ShelfScanApp` が「`Scaffold`・下部タブ・`NavHost`・`SnackbarHost`」を持ち、「各画面の上部は `TopAppBar`」とするが、
`TopAppBar` を誰が出すかと、上下の余白（insets）の分担は書いていない。次のように決めた。

- 外側の `Scaffold`（`ShelfScanApp`）は下部タブとスナックバーだけ。`contentWindowInsets` は 0 にし、
  `NavHost` に `padding(innerPadding).consumeWindowInsets(innerPadding)` を付ける。下部タブを隠す画面では
  `SnackbarHost` に `navigationBarsPadding()` を付ける。
- `TopAppBar` は各画面が共通の `ui/ScreenTopBar(title, onBack)` で出し、中身がある画面は自分の `Scaffold` を持つ。
- 「ISBN で探す」・スキャンの仮の画面は `ScreenTopBar` だけを出す。Phase 3・4 で中身を足すときは画面側に `Scaffold` を置く。
- 表紙の表示は `ui/books/BookCover(coverUrl, modifier)`（結果カードでも使える）。

エミュレータでの表示は未確認（Phase 4 でまとめて確かめる）。FAB とスナックバーは別の `Scaffold` にあるため、
削除後に本棚で出るスナックバーが FAB に重なる可能性がある。

Phase 4 のエミュレータでは、削除直後の `dump` で、スナックバーの文字が y=2005〜2058、FAB のアイコンが y=1980〜2043 で、
縦の位置が重なった。横は、文字が x=74〜479、アイコンが x=671〜734 で、FAB の左端はスクリーンショットから約 630。
スナックバーは画面の幅いっぱいなので FAB に重なると推測している（撮影時には消えていて、画像では未確認）。
ほかの本棚・手入力で登録・スキャンの画面は、撮ったスクリーンショットで余白の崩れは無かった。

## 選択肢
1. 上の分担を `docs/spec.md`「画面と遷移」に 1〜2 行で書く（推奨）。
2. 書かずに生成ごとの判断に任せる。
