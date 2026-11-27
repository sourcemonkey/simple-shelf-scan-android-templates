# アプリを表示したまま `install` すると、直後の `launch` でアプリが前面に出ない

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: `bin/emulator.sh` か手順で対処するか

## 何が起きたか
アプリを表示した状態で `bin/emulator.sh install`（上書き）→ `launch` を実行すると、システムの画面に向いた。

```
Warning: Activity not started, intent has been delivered to currently running top-most instance.
Activity: com.android.systemui/com.android.wm.shell.packageupdate.PackageUpdateActivity
```

もう一度 `launch` するとアプリの `MainActivity` になり、`dump` も取れた。起きたのは 1 回の上書きインストールだけで、
再現するかは確かめていない。

## 選択肢
1. テンプレートは変えない（推奨。`launch` を打ち直せば進む）。
2. `bin/emulator.sh launch` で前面の画面を確かめ、違えば起動し直す。
