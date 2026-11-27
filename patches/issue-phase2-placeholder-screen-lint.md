# 見出しだけの仮の画面を `Scaffold` で書くと Android Lint が失敗する

- フェーズ: 2
- 状態: 未解決
- 決めてほしいこと: 手順 4 に仮の画面の書き方を足すか

## 何が起きたか
仮の画面を `Scaffold(topBar = { … }) { _ -> }` と書くと、1 回目の `bin/ci` が `lintDebug` で失敗した（2 件）。

```
LookupScreen.kt:12: Error: Content padding parameter _ is not used [UnusedMaterial3ScaffoldPaddingParameter from androidx.compose.material3]
ScanScreen.kt:12: Error: Content padding parameter _ is not used [UnusedMaterial3ScaffoldPaddingParameter from androidx.compose.material3]
```

`Scaffold` をやめて `TopAppBar` だけを出す形にし、2 回目の `bin/ci` で通った。

同じ回の `compileDebugKotlin` で、`headlineContent` を引数に渡す `ListItem` に非推奨の警告も出た。
末尾ラムダに見出しを渡す形に直して警告は消えた。

```
BooksScreen.kt:68:13 'fun ListItem(headlineContent: ComposableFunction0<Unit>, …): Unit' is deprecated. Use the overload where `headlineContent` is now a trailing `content` lambda.
```

## 選択肢
1. テンプレートは変えない（推奨。どちらもビルドの出力を読めばその場で直せる）。
2. `phases/phase2-books.md` 手順 4 に「仮の画面は `TopAppBar` だけを出す」と足す。
