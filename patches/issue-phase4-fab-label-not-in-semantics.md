# 本棚の FAB の文字が読み上げ情報に出ず、`tap "手入力で登録"` が失敗する

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: FAB のラベルの持たせ方を `docs/spec.md` に書くか

## 何が起きたか
`docs/spec.md`「本棚」どおり `ExtendedFloatingActionButton(text, icon, onClick)` を使い、アイコンを
`contentDescription = null` にした Phase 2 の生成物で、Phase 4 手順 4 の 2 つ目が失敗した。

```
「手入力で登録」が画面にありません（bin/emulator.sh dump で確かめる）。
```

画面には「＋ 手入力で登録」が表示されていたが、`dump` には FAB の `text` も `content-desc` も無かった（2 回とも）。
アイコンの `contentDescription` を「手入力で登録」にすると `desc=手入力で登録` が出て、`tap` が通った。
このオーバーロードが `text` 側のセマンティクスを消していると推測している。読み上げ（TalkBack）でも
ラベルが無いと考えられるが、確かめていない。

このセッションでは生成物の `ui/books/BooksScreen.kt` だけを直した（テンプレートは未変更）。

ライブラリのソースで原因を確かめようとした次のコマンドは、権限で拒否された（`~/.gradle` は作業ディレクトリの外）。

```
find in '/Users/…/.gradle/caches/modules-2/files-2.1/androidx.compose.material3' was blocked.
```

## 選択肢
1. `docs/spec.md`「本棚」の FAB の行に「アイコンの `contentDescription` を「手入力で登録」にする（`text` は読み上げ情報に出ない）」と足す（推奨）。
2. `onClick` と中身（`Icon` + `Text`）を渡すオーバーロードを使うと書く（`dump` に出るかは未確認）。
