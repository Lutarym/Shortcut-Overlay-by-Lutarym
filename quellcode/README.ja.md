# Shortcut Overlay by Lutarym

[English](README.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **日本語**

**macOS** と **Windows** 用の小さなアプリです。Mac では、**⌘ Command**、**⌥ Option**、**⌃ Control**、**fn** のいずれかを少し長く押すと、前面のアプリに合わせて、**その組み合わせだけ**のショートカットがウインドウに表示されます。Windows では **Ctrl**、**Alt**、**Win** で同じように動作します（[Windows](#windows) を参照）。

![「このアプリについて」のウインドウ](docs/ueber-fenster.png)

## 機能

- **正確な組み合わせ:** ⌘ だけなら ⌘ のショートカット（⌘C、⌘V など）だけを表示し、⌥⌘ や ⇧⌘ は表示しません。さらに ⌥ を押すと、すぐに ⌥⌘ のショートカットに切り替わります。⌃⌘、⌃⌥、fn なども同様です。
- **⇧ Shift も組み合わせに含まれます**（例: ⇧⌘ でスクリーンショットのショートカットを表示）。ただし Shift だけではウインドウは開きません。
- **ショートカットの3つの情報源:**
  1. 使用中のアプリのメニューバー。アクセシビリティ機能でその場で読み取り、メニューごと（ファイル、編集など）に分類
  2. システム全体のショートカットの一覧（Spotlight、スクリーンショット、Mission Control、テキスト操作など）。`macos/Sources/SystemShortcuts.swift` で追加可能
  3. 現在のキーボード配列の ⌥ 特殊文字（ドイツ語配列の例: ⌥L = @、⌥E = €）
- **位置:** 中央、上/下中央、四隅、マウスポインタの位置、カスタム位置
- **6種類のデザイン:** ガラス、ダーク、ライト、コンパクト、カラフル、ターミナル
- **4つの言語:** ドイツ語、英語、フランス語、日本語。システムの言語に従い、その他の言語では英語になります。
- **自動起動:** ⌘ メニューの「ログイン時に開く」。初回起動時に一度だけ確認します。
- **表示までの時間を調整可能**（すぐに～1.5 秒）。別のキーやマウスを使うとすぐに消えるため、普通に ⌘C を押したときには何も表示されません。

## ダウンロード

インストール用ファイルは **[Releases](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/releases)** にあります。

| お使いのコンピューター | ファイル |
|---|---|
| Apple シリコン（ › この Mac について:「チップ Apple M…」） | `ShortcutOverlay-AppleSilicon.dmg`（または `…-app.zip`） |
| Intel（ › この Mac について:「プロセッサ … Intel」） | `ShortcutOverlay-Intel.dmg`（または `…-app.zip`） |
| Windows 10/11 (x64) | `ShortcutOverlay-Setup-<version>.exe` |

Mac: DMG を開き、**ShortcutOverlay.app** を **アプリケーション** フォルダへドラッグします。

**このアプリは Apple の公証を受けていません。** 最初に開くと、macOS が確認できないと表示します。その場合はメッセージを閉じ、*システム設定 › プライバシーとセキュリティ* を開いて下へスクロールし、「ShortcutOverlay」の **このまま開く** をクリックしてください（macOS 14 まではアプリを右クリック › 開く でも可）。

## アクセシビリティの許可（1回だけ）

アプリがキーを検出しメニューを読み取れるように、*システム設定 › プライバシーとセキュリティ › アクセシビリティ* で **ShortcutOverlay** のスイッチをオンにします（項目がない場合は *アプリケーション* からアプリをリストへドラッグ）。メニューバーのメニュー（⌘ アイコン）に「✓ アクセシビリティが許可されています」と表示されます。

アップデートや再ビルドの後はアプリの署名が変わり、macOS は以前の許可を認識しなくなります。「–」で項目を削除し、もう一度追加してください。

## 自動起動

⌘ メニューの **ログイン時に開く** でオン/オフを切り替えます。初回起動時に一度だけ確認します。

- **macOS 13 以降:** アプリはログイン項目として登録され、*システム設定 › 一般 › ログイン項目* に表示されます。macOS が許可を求める場合は、メニューに「許可が必要…」と表示され、設定が開きます。
- **macOS 12:** ログイン時にアプリを起動する `~/Library/LaunchAgents/local.shortcutoverlay.plist` を作成（または削除）します。

アプリの場所が記録されるため、*アプリケーション* フォルダに置いてからオンにすることをお勧めします。

## 自分でビルドする

Xcode または Command Line Tools（`xcode-select --install`）が必要です。Xcode プロジェクトは不要です。

```bash
cd macos
./build.sh            # この Mac のアーキテクチャ用 → build/<arch>/ShortcutOverlay.app
./build.sh arm64      # Apple シリコン
./build-intel.sh      # Intel (x86_64)、Apple シリコン上でも可
./make-dmg.sh         # 両方のバージョン + DMG/ZIP を macos/dist/ に作成
```

Intel ビルドについて: 現在の Command Line Tools には `libswiftCompatibility56` が arm64 用しか含まれていません。そのため `build.sh` は x86_64 を `-runtime-compatibility-version none` でビルドします。Intel Mac では macOS 12.3 以降を推奨します。

| ファイル | 内容 |
|---|---|
| `macos/Sources/main.swift` | 開始点 |
| `macos/Sources/AppController.swift` | キーの監視、表示までの時間、メニューバーのメニュー、キャッシュ |
| `macos/Sources/MenuShortcutReader.swift` | 使用中のアプリのメニューのショートカットを読み取る |
| `macos/Sources/SystemShortcuts.swift` | システム全体のショートカットの一覧 |
| `macos/Sources/KeyboardLayoutChars.swift` | キーボード配列の ⌥ 特殊文字 |
| `macos/Sources/Overlay.swift`、`Theme.swift` | ウインドウ、位置、デザイン |
| `macos/Sources/AboutWindow.swift` | 「このアプリについて」のウインドウ（バージョン、ライセンス、リンク） |
| `macos/Sources/Lang.swift` | 4つの言語のテキスト |
| `macos/Sources/Models.swift`、`KeySymbols.swift` | データモデル、キーの記号 |

## 動作環境

- macOS 12 (Monterey) 以降
- Apple シリコンまたは Intel（Intel は macOS 12.3 以降を推奨）

## プライバシー

アクセシビリティの許可は、使用中のアプリのメニューの読み取りと修飾キーの検出のために、**この Mac の中だけ**で使われます。アプリは**データを送信せず**、**ネットワーク接続も行いません**。

## 制限

- アプリがメニューバーに表示していないショートカット（エディター固有のものやゲームのものなど）は認識できません。
- システム設定で変更したシステムのショートカットは、標準の値で表示されます。
- 一部のアプリ（Electron、Java）は、アクセシビリティ機能から不完全なメニューしか提供しません。

## Windows

Windows 版（Windows 10/11、x64）は [`windows/`](windows/) にあります。通知領域に常駐し、**Ctrl**、**Alt**、**Win** を押している間、その組み合わせのショートカットを表示します（Shift も組み合わせに含まれます）。Releases の `ShortcutOverlay-Setup-<version>.exe` でインストールします。詳細、ビルド方法、制限は [`windows/README.ja.md`](windows/README.ja.md) を参照してください。

GitHub のワークフロー [`.github/workflows/build.yml`](../.github/workflows/build.yml) が Windows のインストーラーと Mac のファイルを自動で作成し、リリースに添付します。

## 免責事項

本ソフトウェアは**無保証**で提供されます。表示されるショートカットの正確さや完全さは保証されません。ご自身の責任でご利用ください。

## ライセンスと作者

[GPL-3.0](LICENSE) のオープンソースです。© 2026 **Lutarym**.
不具合や要望は [Issue](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/issues) でお知らせください。
