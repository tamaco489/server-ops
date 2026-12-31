# サーバー状態通知の systemd サービスの登録

サーバーの起動時とシャットダウン時に Slack へ通知するスクリプトを、systemd サービスとして登録し、有効化する手順です。

## 前提

- `server-ops` を対象サーバーへ clone している
- `tmp/secrets/` に Slack の認証情報を保存している
- 対象サーバーで `sudo` を実行できる

## 登録

対象サーバーで、リポジトリのルートから次のスクリプトを実行します。

```bash
./status-notification/install.sh
```

スクリプトは、起動用と終了用の systemd 設定ファイルを `/etc/systemd/system/` へコピーし、systemd へ再読み込みさせ、両サービスを有効化します。最後に、有効化状態を表示します。

```txt
Created symlink '/etc/systemd/system/multi-user.target.wants/server-status-start.service' → '/etc/systemd/system/server-status-start.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/server-status-stop.service' → '/etc/systemd/system/server-status-stop.service'.
enabled
enabled
```

## 確認

登録されたことと、現在の実行状態を確認します。

```bash
systemctl status server-status-start.service server-status-stop.service --no-pager
```

`Loaded` に `enabled` と表示されれば、次回起動時から systemd が対象サービスを開始します。起動処理やシャットダウン処理の実行中ではないときは、`Active` に `inactive (dead)` と表示されます。
