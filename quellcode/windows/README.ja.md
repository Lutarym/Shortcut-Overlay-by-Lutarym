# Windows 版 Shortcut Overlay

[English](README.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **日本語**

Windows 10/11 (x64) 用の小さな常駐アプリです。**Ctrl**、**Alt**、**Win** のいずれかを少し長く押すと、**その組み合わせだけ**のショートカットがウィンドウに表示されます。

- **Ctrl** だけなら Ctrl のショートカット（Ctrl+C コピー、Ctrl+V 貼り付けなど）だけを表示し、Ctrl+Shift や Ctrl+Alt は表示しません。
- さらに **Alt** を押すと、すぐに Ctrl+Alt のショートカットに切り替わります。Win+Ctrl、Alt+Shift なども同様です。
- **Shift** は組み合わせの一部として扱われますが、それだけではウィンドウは開きません。
- 普通にショートカット（例: Ctrl+C）を押しても何も表示されません。ウィンドウは短い待ち時間（初期値 0.6 秒）の後に表示され、別のキーやマウスのクリックで消えます。
- ウィンドウが表示された後に Win や Alt を離しても、スタートメニューやメニューバーは開きません。

同じリポジトリにある macOS 版の Windows 版です。**Lutarym** による GPL-3.0 のオープンソースです。

ドイツ語、英語、フランス語、日本語に対応しています。Windows の表示言語に従い、その他の言語では英語になります。

## インストール

Releases から `ShortcutOverlay-Setup-<version>.exe` をダウンロードして実行します。管理者権限は不要で、.NET も含まれています。`%LOCALAPPDATA%\Programs\ShortcutOverlay` にインストールされ、スタートメニューの項目と自動起動（解除可能）が追加されます。アンインストールは *設定 › アプリ* から行います。

インストーラーは署名されていません。そのため初回起動時に Windows SmartScreen が「Windows によって PC が保護されました」と表示します。**詳細情報 › 実行** をクリックしてください。

## ショートカットの情報源

1. **使用中のアプリのメニュー**: 従来の Win32 メニューバーを直接読み取り、メニューごと（ファイル、編集など）に分類します。無効な項目は薄く表示されます。
2. **使用中のアプリのコントロール**: UI Automation で取得します（ボタンやメニュー項目に示されたショートカット。例:「太字 (Ctrl+B)」）。
3. **内蔵リスト**: エクスプローラー、ブラウザー（Chrome、Edge、Firefox、Brave、Opera、Vivaldi）、Word、Excel、PowerPoint、Outlook、VS Code、メモ帳、Teams。`src/BuiltInLists.cs` にあります。
4. **Windows 全体のショートカット**と一般的なテキスト操作: 同じく `src/BuiltInLists.cs` にあり、簡単に追加できます（形式 `修飾キー|キー|説明`、翻訳は `src/Lang.cs`）。
5. **Ctrl+Alt（AltGr）の特殊文字**: 現在のキーボード配列から取得します（ドイツ語配列の例: Q = @、E = €、7 = {）。

## 通知領域のアイコン

アイコンを右クリックします（Windows 11 では ^ の中に隠れている場合があります）。

- **表示までの時間**: すぐに、0.3 秒、0.6 秒、1.0 秒、1.5 秒
- **位置**: 中央、上、下、左、右、四隅、マウスポインターの位置、カスタム位置（ドラッグで設定）
- **デザイン**: ガラス、ダーク、ライト、コンパクト、カラフル、ターミナル
- **表示に使うキー**: Ctrl、Alt、Win を個別にオン/オフ
- **表示する内容**: アプリのショートカット、Windows のショートカット、テキスト操作、特殊文字
- Windows と同時に起動、プレビュー、このアプリについて、終了

アイコンをダブルクリックするとプレビューが表示されます。設定は `%APPDATA%\ShortcutOverlay\settings.json` に保存されます。

## 自分でビルドする

必要なもの: [.NET 8 SDK](https://dotnet.microsoft.com/download) と [NSIS](https://nsis.sourceforge.io/)（`makensis`）。

Windows の場合:

```powershell
dotnet publish src/ShortcutOverlay.csproj -c Release -r win-x64 --self-contained true -o publish
cd installer
makensis -DVERSION=1.0.0 -DSRCDIR=..\publish -DOUTFILE=..\dist\ShortcutOverlay-Setup-1.0.0.exe installer.nsi
```

Linux/macOS では `./build.sh` を使います（クロスビルド。.NET SDK に、Microsoft の公式 SDK と同じくパッケージ `Microsoft.NET.Sdk.WindowsDesktop` が含まれている必要があります）。

GitHub Actions の場合: ワークフロー `.github/workflows/build.yml` がプッシュのたびにインストーラーを作成し、タグ `v*` ではリリースに添付します。

## ファイル

| ファイル | 内容 |
|---|---|
| `src/App.cs` | 起動、キーボード/マウスのフック、待ち時間、制御 |
| `src/AppReader.cs` | 使用中のアプリのメニュー（Win32）とコントロール（UI Automation）、AltGr の文字を読み取る |
| `src/BuiltInLists.cs` | Windows、テキスト、アプリのショートカット（追加可能） |
| `src/Lang.cs` | 4つの言語のテキスト |
| `src/Collector.cs` | 押している組み合わせで絞り込み、重複を除く |
| `src/OverlayWindow.cs` | オーバーレイのウィンドウ、レイアウト、位置 |
| `src/Themes.cs` | 6種類のデザイン |
| `src/Tray.cs` | 通知領域のアイコンとメニュー |
| `src/AboutWindow.cs` | ライセンスと免責事項を含む「このアプリについて」のウィンドウ |
| `installer/installer.nsi` | NSIS インストーラー |

## 制限

- 最近のアプリ（Office のリボン、ブラウザー、Electron アプリなど）の多くには、読み取れるメニューバーがありません。そのため主なアプリには内蔵リストがあり、その他のアプリでは UI Automation で公開されている内容だけを表示します。
- 管理者権限で動作しているウィンドウでは、キーを検出できないことがあります（Windows のセキュリティ上の制限）。
- Windows やアプリで変更したショートカットは、リストでは標準の値のまま表示されます。
- Word、Excel、PowerPoint のショートカットは言語によって異なります。リストは Windows の言語に従うため、Office が別の言語の場合は一致しません。

## 免責事項

本ソフトウェアは無保証で提供されます（[LICENSE](LICENSE) を参照）。表示されるショートカットの正確さや完全さは保証されません。
