# Phase 4: バーコードスキャン・エミュレータでの確認・README

> **実行場所**: プロジェクトルート。

## 読む docs

`docs/features.md`（「バーコードスキャン」）、`docs/setup.md`（「自分の端末へ入れる」「エミュレータ」）、`docs/spec.md`（「画面と遷移」の表）。

## 実行手順

1. 依存の「カメラ・バーコード」を足す。`AndroidManifest.xml` に `CAMERA`・`VIBRATE` と `uses-feature`。
2. スキャンの画面と `ScanViewModel`。`ScanRoute` と下部タブ「スキャン」（「本棚」と「ISBN で探す」の間）を足す。
   結果カードの「キャンセルする」は Phase 3 で作ってある。
3. テスト（`docs/features.md` のスキャンの「テスト」）。`./gradlew ktlintFormat` → `bin/ci` が終了コード 0。
4. エミュレータで確かめる（`bin/emulator.sh start` → `install` → `launch`）。各手順の後に `dump` で期待の文字を確かめる:
   - 下部タブ: `tap "スキャン"` → 見出し「スキャン」→ `tap "ISBN で探す"` → 見出し「ISBN で探す」→ `tap "本棚"` →「蔵書がありません。」
   - 手入力: `tap "手入力で登録"` → `tap "書名"` → `type "Test Book"` → `key KEYCODE_BACK`（キーボードを閉じる。出ていないときは送らない。前の画面へ戻るため）→ `tap "保存"` → 見出し「Test Book」と「登録しました: Test Book」→
     「削除」→「削除」→ 本棚に戻り「削除しました: Test Book」
   - スキャン: `tap "スキャン"` →「「カメラを起動」を押してください」→ `bin/emulator.sh grant android.permission.CAMERA` → `tap "カメラを起動"` →
     「バーコードを映してください」か「カメラが見つかりません」「カメラを使えません（…）」のどれか。
     「バーコードを映してください」のときは `tap "停止"` →「停止しました」
   - `logcat` が空。`bin/emulator.sh reset-app` → `bin/emulator.sh stop`
   （ネットワークからの書誌取得とカメラの読み取りはエミュレータでは確かめない）
5. `README.md` を書く: 概要 / 前提ツールと準備（`docs/setup.md`「前提ツール」。SDK・AVD・API キーは利用者が行う）/
   開発の流れ（`bin/doctor.sh` → `bin/ci` → エミュレータでの確認）/ 自分の端末へ入れる /
   バックアップが無いこと（アンインストール・機種変更でデータは消える）。値は `docs/setup.md` から写し、docs へのリンクで済む所はリンクにする。

## 完了基準

- [ ] `bin/ci` が終了コード 0
- [ ] エミュレータで手順 4 がすべて通り、`logcat` が空
- [ ] README に上記の各節がある

## ユーザーが手で確認すること（報告に列挙する）

- debug 版を実機に入れ（`docs/setup.md`「自分の端末へ入れる」）、「ISBN で探す」で `9784101010014` を探して書名が出ること
- スキャンでバーコードを読んで登録まで通り、本棚に表紙付きで出ること。価格コード（192…）を読んでも何も起きないこと
- 登録後もカメラを止めずに次の本を読めること、「キャンセルする」で結果が消えて同じ本をすぐ読み直せること
- 読み取り時に振動とビープ音が出ること
