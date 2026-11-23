# NixOS desktop configuration

NixOS-WSLで使用していたサーバー設定を、通常のNixOSデスクトップ向けに移植したものです。
今回の範囲は設定の書き出しまでです。TailscaleとTailscale Serveは維持し、EasyTierへの移行は次回行います。
元のWSLの設定・稼働中のサービスは変更していません。

## 残した設定

- Vaultwarden（SQLite、バックアップ先 `/var/backup/vaultwarden`）
- dufs（WebDAV、`/srv/storage/zotero`、ループバックの5000番）
- Samba（`/srv/storage/share`、SMBはTailscaleインターフェースだけ許可）
- Gatus（8080番、SQLite）
- Tailscale SSH・Serve（Gatus、`/vaultwarden`、`/dufs`）
- Home ManagerのGit・GitHub CLI・Nushell・Neovim・Codex
- `system.stateVersion` / `home.stateVersion` は元の `26.05` のまま

Nixpkgsは移植元で使っていた `1f607aa79b6356ed45d3cd3c8079c196e79efa2c` に固定し、
Home Managerは対応する `release-26.05` を `flake.lock` で固定しています。
Tailscaleの独自バージョン固定も元の設定を残しています。

## 移植のための変更

- NixOS-WSLモジュールと `wsl.*` を削除
- Windowsの `ssh.exe` 指定を削除し、LinuxのSSHを使用
- Home Managerのチャネル参照をFlake入力に変更
- 通常のNixOSで必要な `nixos` ユーザー、NetworkManager、UEFI起動の既定値を追加
- Windowsとポートを分けるためのTailscaleの41642番指定を削除
- HDDの付け外しスクリプト・Windowsタスク連携・独自マウント設定を削除
- dufsのパスワードハッシュをリポジトリから除外し、実機の `/var/lib/dufs/config.yaml` に分離
- dufsのsystemd設定の綴りを `ReadWritePaths` に修正

`/srv/storage` の配置は移植先で決めます。同じルートディスク内のディレクトリでも、
別ディスクのマウント先でも構いません。別ディスクを使う場合は通常の
`hardware-configuration.nix` / `fileSystems` で設定します。
付け外し用のコマンド、独自のUUID管理、マウント用の追加サービスはありません。

## 移植先で使う

既にNixOSがインストールされた **x86_64・UEFIのPC** を基本にしています。
デスクトップ環境の追加は含みません。BIOS起動・他アーキテクチャでは起動設定も調整してください。

非公開リポジトリなので、クローン前に移植先でGitHub認証を済ませます。
Gitの秘密鍵やGitHubのログイン情報はこのリポジトリには入りません。

```sh
git clone git@github.com:cotrin8672/nixos-config.git
cd nixos-config

# 移植先の実際のファイルシステムを設定してから生成する。
# 既存のhardware-configuration.nixに独自設定があれば、それも引き継ぐ。
sudo nixos-generate-config --show-hardware-config > hardware-configuration.nix
git add hardware-configuration.nix

nix --extra-experimental-features 'nix-command flakes' flake check --no-build
sudo nixos-rebuild build --flake .#nixos
```

`hardware-configuration.nix` は意図的に同梱していません。生成した実機のファイルを使います。
`examples/hardware-configuration.nix` は評価用の例で、実機に流用しないでください。
FlakeはGit管理下のファイルを使うため、生成後の `git add` が必要です。

ビルド後、ディスク構成、`nixos` ユーザー、VaultwardenのURLを確認して適用します。
現在のユーザーが `nixos` 以外なら、適用前に `configuration.nix` と `home.nix` のユーザー名・
ホームディレクトリを移植先に合わせるか、既存のログイン用アカウントの設定も引き継いでください。

```sh
sudo nixos-rebuild switch --flake .#nixos
sudo passwd nixos
sudo tailscale up --ssh
```

新しいTailscale端末には別のDNS名が割り当てられることがあります。
`services/vaultwarden.nix` の `DOMAIN` は元の端末のURLを残しているので、
移植先の実際のHTTPS URLに合わせて変更・再構築してください。
稼働中のWSLと同時に使う間は、Tailscaleの端末状態を複製せず新しい端末として参加します。

## dufsの認証設定

`examples/dufs.yaml` を参考に、実機に認証情報を用意します。
既存のパスワードを維持する場合は、WSLで使っているdufsのYAMLを安全な経路で移します。
移植元のdufsはNixが生成したYAMLを使用しているため、場所は次のコマンドの
`--config` 引数から確認できます（YAMLの内容はGitに追加しないでください）。

```sh
# 移植元のWSLで確認する
systemctl show dufs --property=ExecStart --value
```

新しい設定を作る場合は例をコピーし、パスワードのプレースホルダーを置き換えます。
既存の設定を移す場合も、移植先では次の所有者・権限にしてください。

```sh
sudo install -d -o dufs -g dufs -m 0750 /var/lib/dufs
sudo install -o dufs -g dufs -m 0600 /安全に転送した/dufs.yaml /var/lib/dufs/config.yaml
sudo systemctl restart dufs
```

このファイルを用意するまで、dufsの起動は失敗します。

## サービスの実データ

Gitには設定だけを入れています。次のデータ・認証情報は別途移行が必要です。

| 対象 | 元の保存場所 | 移行時の注意 |
| --- | --- | --- |
| ファイル共有・Zotero | `/srv/storage` | 別ディスクなら接続後にマウント先を設定。移植先の `share:storage` / `dufs:dufs` の所有権に合わせる |
| Vaultwarden | `/var/lib/vaultwarden` | DB、添付、鍵を一式バックアップし、移植先のVaultwardenを停止して復元 |
| Vaultwardenのバックアップ | `/var/backup/vaultwarden` | 必要な世代を別途転送 |
| Gatus履歴 | `/var/lib/gatus` | SQLiteの整合性を保ってバックアップ・復元 |
| Sambaアカウント | `/var/lib/samba` | 実行時の認証DBはGitに含めない。`sudo smbpasswd -a share` で再作成も可能 |
| dufsの認証 | 元のdufs YAML | 移植先では `/var/lib/dufs/config.yaml` として保存 |
| Tailscale・GitHub・SSHの認証 | 各サービスの状態・ホームディレクトリ | 移植先で再認証、または必要な鍵だけ安全に転送 |

SQLiteの稼働中ファイルを単独でコピーせず、サービスを停止するか整合性のあるバックアップを使います。
この書き出し作業ではサービスの停止・DBコピー・ディスク操作は行っていません。

## 確認

実機の `hardware-configuration.nix` を追加した後に実行します。

```sh
nix flake check --no-build
sudo nixos-rebuild build --flake .#nixos
```

書き出し時は評価用のハードウェア設定を使い、NixOS構成の評価とサービス定義の生成を確認しています。
移植先の実機での起動・ネットワーク・実データを使った動作確認は別途必要です。

参考: [NixOSのハードウェア設定生成](https://wiki.nixos.org/wiki/Nixos-generate-config)、
[Home ManagerのFlake構成](https://nix-community.github.io/home-manager/nix-flakes.html)。
