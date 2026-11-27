# 指定どおりのランチャーアイコンの置き場に Android Lint の警告が出る

- フェーズ: 1
- 状態: 未解決
- 決めてほしいこと: `docs/setup.md` のアイコンの置き場を `mipmap-anydpi/` に変えるか

## 何が起きたか

`docs/setup.md` のとおり `mipmap-anydpi-v26/ic_launcher.xml` に置くと、minSdk が 26 なので `./gradlew lintDebug` が
警告 `ObsoleteSdkInt` を出す（終了コードは 0）。

```
This folder configuration (v26) is unnecessary; minSdkVersion is 26. Merge all the resources in this folder into mipmap-anydpi.
```

## 選択肢

1. `docs/setup.md` を `mipmap-anydpi/ic_launcher.xml` に変える（推奨。変更後の lint とアイコン表示は未確認）
2. 警告のまま残す
