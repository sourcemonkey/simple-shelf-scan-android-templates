# 「再試行しない」が OkHttp の自動再試行も止めるのかが決まらない

- フェーズ: 3
- 状態: 未解決
- 決めてほしいこと: 共有の `OkHttpClient` に `retryOnConnectionFailure(false)` を付けるか

## 何が起きたか

`docs/features.md`「処理」は、失敗は `Log.w` を出して次の取得元へ進む（再試行しない）とする。
OkHttp は既定（`retryOnConnectionFailure = true`）で、接続の失敗時に別の経路を試すなどの再試行をクライアント内部で行う。
「再試行しない」がアプリのコードで繰り返さないことだけを指すのか、この既定も無効にするのかが読み取れない。

今回の生成ではアプリのコードで再試行せず、`OkHttpClient` は既定のままにした（タイムアウトの 3 秒だけを設定）。
このクライアントは Coil の表紙の取得にも使う。

## 選択肢

1. 「アプリのコードでは再試行しない（OkHttp の設定は既定のまま）」と書く（推奨。IPv6 / IPv4 などの経路の切り替えが残る）
2. 「`retryOnConnectionFailure(false)` を付ける」と書く
