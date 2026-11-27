# `allowBackup` が未指定で、「機種変更でデータは消える」と食い違う可能性がある

- フェーズ: 4
- 状態: 未解決
- 決めてほしいこと: Android の自動バックアップ・端末間の移行を無効にするか、README に書く内容を変えるか

## 何が起きたか

- `phases/phase4-scan.md` の手順 5 は README に「バックアップが無いこと（アンインストール・機種変更でデータは消える）」を書くとしている。
- 生成物の `AndroidManifest.xml` と、マージ後のマニフェスト（`app/build/intermediates/merged_manifest/debug/`）を検索したが、
  `allowBackup`・`dataExtractionRules`・`fullBackupContent` はどれも無かった。`docs/` にも指定は無い。
- `allowBackup` の既定値は有効なので、端末の設定によっては Room の DB が Google のバックアップや端末間の移行で
  引き継がれる可能性がある。実機での復元は確かめていない。
- 今回の README は手順書のとおりに書いた。

## 選択肢

1. `docs/setup.md` に、`android:allowBackup="false"` と、端末間の移行も対象外にする `dataExtractionRules` を指定する（README の記述に実装を合わせる。実機での確認が要る）
2. 自動バックアップは有効のままにし、README に書く内容を「アプリ独自のバックアップは無い。OS のバックアップでの復元は保証しない」に変える（推奨。データが残る側に倒れる）
3. 今のままにする
