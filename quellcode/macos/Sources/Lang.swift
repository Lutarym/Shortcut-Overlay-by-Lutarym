import Foundation

/// Texte der App in Deutsch, Englisch, Französisch und Japanisch.
/// Der deutsche Text ist der Schlüssel. Es gilt die Sprache des Macs,
/// bei allen anderen Sprachen Englisch.
enum Lang {
    static let code: String = {
        let c = String((Locale.preferredLanguages.first ?? "en").prefix(2))
        return ["de", "fr", "ja"].contains(c) ? c : "en"
    }()

    /// Jede Zeile: Deutsch|Englisch|Französisch|Japanisch
    private static let table: [String: String] = {
        guard let column = ["en": 1, "fr": 2, "ja": 3][code] else { return [:] }
        var t: [String: String] = [:]
        for line in rows.split(separator: "\n") {
            let p = line.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            if p.count == 4 { t[p[0]] = p[column] }
        }
        return t
    }()

    static func text(_ german: String) -> String { table[german] ?? german }

    private static let rows = #"""
unbekannt|unknown|inconnue|不明
Diese Software wird ohne Gewähr bereitgestellt. Für die Richtigkeit und Vollständigkeit der angezeigten Tastenkürzel wird keine Garantie übernommen. Nutzung auf eigene Gefahr.|This software is provided without warranty. No guarantee is given that the shortcuts shown are correct or complete. Use at your own risk.|Ce logiciel est fourni sans garantie. L’exactitude et l’exhaustivité des raccourcis affichés ne sont pas garanties. Utilisation à vos propres risques.|本ソフトウェアは無保証で提供されます。表示されるショートカットの正確さや完全さは保証されません。ご自身の責任でご利用ください。
Version {0} (Build {1}) · {2}|Version {0} (build {1}) · {2}|Version {0} (build {1}) · {2}|バージョン {0}（ビルド {1}）· {2}
Entwickelt von {0}|Developed by {0}|Développé par {0}|開発: {0}
Zeigt beim Halten von ⌘, ⌥, ⌃ oder fn alle Tastenkürzel der aktiven App und des Systems für genau diese Tastenkombination an.|While you hold ⌘, ⌥, ⌃ or fn, shows all shortcuts of the active app and the system for exactly this key combination.|Lorsque vous maintenez ⌘, ⌥, ⌃ ou fn, affiche tous les raccourcis de l’app active et du système pour cette combinaison précise.|⌘、⌥、⌃、fn を押している間、その組み合わせで使える、使用中のアプリとシステムのショートカットをすべて表示します。
Open Source|Open source|Open source|オープンソース
Open Source unter der GPL-3.0. Der Quellcode ist frei einsehbar.|Open source under the GPL-3.0. The source code is freely available.|Open source sous GPL-3.0. Le code source est librement consultable.|GPL-3.0 のオープンソースです。ソースコードは自由に閲覧できます。
Lizenz anzeigen …|Show licence …|Afficher la licence …|ライセンスを表示…
Quellcode · Fehler melden|Source code · Report a bug|Code source · Signaler une erreur|ソースコード · 不具合の報告
Fehler melden (GitHub Issues)|Report a bug (GitHub Issues)|Signaler une erreur (GitHub Issues)|不具合を報告（GitHub Issues）
Haftungsausschluss|Disclaimer|Avertissement|免責事項
Datenschutz & Berechtigungen|Privacy & permissions|Confidentialité et autorisations|プライバシーと権限
Die Bedienungshilfen-Freigabe wird nur lokal genutzt: zum Lesen der Menüs der aktiven App und zum Erkennen der Modifier-Tasten. Es werden keine Daten gesendet, die App baut keine Netzwerkverbindung auf.|The Accessibility permission is only used locally: to read the menus of the active app and to detect the modifier keys. No data is sent, and the app makes no network connection.|L’autorisation Accessibilité sert uniquement en local : lire les menus de l’app active et détecter les touches de modification. Aucune donnée n’est envoyée, l’app n’établit aucune connexion réseau.|アクセシビリティの許可は、使用中のアプリのメニューの読み取りと修飾キーの検出のために、この Mac の中だけで使われます。データの送信もネットワーク接続も行いません。
Autostart|Open at login|Ouverture automatique|自動起動
Im ⌘-Menü unter „Beim Anmelden starten“ ein- oder ausschalten (macOS 13+: Systemeinstellungen › Allgemein › Anmeldeobjekte).|Turn on or off in the ⌘ menu under “Open at login” (macOS 13+: System Settings › General › Login Items).|À activer ou désactiver dans le menu ⌘ sous « Ouvrir à la connexion » (macOS 13+ : Réglages Système › Général › Ouverture).|⌘ メニューの「ログイン時に開く」でオン/オフを切り替えます（macOS 13 以降: システム設定 › 一般 › ログイン項目）。
Systemvoraussetzungen|System requirements|Configuration requise|動作環境
macOS 12 oder neuer (Intel-Version: macOS 12.3 oder neuer empfohlen).|macOS 12 or later (Intel version: macOS 12.3 or later recommended).|macOS 12 ou version ultérieure (version Intel : macOS 12.3 ou ultérieur recommandé).|macOS 12 以降（Intel 版は macOS 12.3 以降を推奨）。
Lizenz – Shortcut Overlay (GPL-3.0)|Licence – Shortcut Overlay (GPL-3.0)|Licence – Shortcut Overlay (GPL-3.0)|ライセンス – Shortcut Overlay (GPL-3.0)
Über Shortcut Overlay|About Shortcut Overlay|À propos de Shortcut Overlay|Shortcut Overlay について
Über Shortcut Overlay …|About Shortcut Overlay …|À propos de Shortcut Overlay …|Shortcut Overlay について…
✓ Bedienungshilfen-Zugriff erteilt|✓ Accessibility access granted|✓ Accès Accessibilité accordé|✓ アクセシビリティが許可されています
⚠︎ Bedienungshilfen-Zugriff erteilen …|⚠︎ Grant Accessibility access …|⚠︎ Accorder l’accès Accessibilité …|⚠︎ アクセシビリティを許可…
Verzögerung|Delay|Délai|表示までの時間
Sofort|Immediately|Immédiat|すぐに
Position|Position|Position|位置
Design|Design|Design|デザイン
Eigene Position festlegen …|Set custom position …|Définir une position personnalisée …|カスタム位置を設定…
Systemweite Kürzel anzeigen|Show system-wide shortcuts|Afficher les raccourcis du système|システム全体のショートカットを表示
Sonderzeichen bei ⌥ anzeigen|Show special characters with ⌥|Afficher les caractères spéciaux avec ⌥|⌥ で特殊文字を表示
Beim Anmelden starten|Open at login|Ouvrir à la connexion|ログイン時に開く
Beim Anmelden starten (Freigabe nötig …)|Open at login (approval needed …)|Ouvrir à la connexion (autorisation requise …)|ログイン時に開く（許可が必要…）
Beenden|Quit|Quitter|終了
Autostart konnte nicht eingeschaltet werden.|Could not turn on opening at login.|Impossible d’activer l’ouverture à la connexion.|ログイン時に開く設定をオンにできませんでした。
Autostart konnte nicht ausgeschaltet werden.|Could not turn off opening at login.|Impossible de désactiver l’ouverture à la connexion.|ログイン時に開く設定をオフにできませんでした。
Autostart muss noch freigegeben werden.|Opening at login still needs to be approved.|L’ouverture à la connexion doit encore être autorisée.|ログイン時に開くには許可が必要です。
Bitte unter Systemeinstellungen › Allgemein › Anmeldeobjekte „ShortcutOverlay“ erlauben.|Please allow “ShortcutOverlay” under System Settings › General › Login Items.|Veuillez autoriser « ShortcutOverlay » dans Réglages Système › Général › Ouverture.|システム設定 › 一般 › ログイン項目で「ShortcutOverlay」を許可してください。
Shortcut Overlay beim Anmelden automatisch starten?|Open Shortcut Overlay automatically at login?|Ouvrir Shortcut Overlay automatiquement à la connexion ?|ログイン時に Shortcut Overlay を自動で開きますか？
Du kannst das jederzeit im ⌘-Menü unter „Beim Anmelden starten“ ändern.|You can change this at any time in the ⌘ menu under “Open at login”.|Vous pouvez modifier ce choix à tout moment dans le menu ⌘ sous « Ouvrir à la connexion ».|⌘ メニューの「ログイン時に開く」でいつでも変更できます。
Ja|Yes|Oui|はい
Nein|No|Non|いいえ
Leertaste|Space|Espace|スペース
Hilfe|Help|Aide|ヘルプ
Apple-Menü|Apple menu|Menu Pomme|アップルメニュー
{0}  (Akzent-Taste)|{0}  (accent key)|{0}  (touche d’accent)|{0}  （アクセントキー）
Sonderzeichen (Tastaturlayout)|Special characters (keyboard layout)|Caractères spéciaux (disposition du clavier)|特殊文字（キーボード配列）
… und {0} weitere|… and {0} more|… et {0} de plus|…ほか {0} 件
 (Forts.)| (cont.)| (suite)|（続き）
Vorschau|Preview|Aperçu|プレビュー
Ablage|File|Fichier|ファイル
Neues Fenster|New Window|Nouvelle fenêtre|新規ウインドウ
Öffnen …|Open …|Ouvrir …|開く…
Sichern|Save|Enregistrer|保存
Fenster schließen|Close Window|Fermer la fenêtre|ウインドウを閉じる
Bearbeiten|Edit|Édition|編集
Widerrufen|Undo|Annuler|取り消す
Ausschneiden|Cut|Couper|カット
Kopieren|Copy|Copier|コピー
Einsetzen|Paste|Coller|ペースト
Alles auswählen|Select All|Tout sélectionner|すべてを選択
System|System|Système|システム
Bedienungshilfen-Zugriff fehlt: App-Kürzel können nicht gelesen werden. Siehe Menüleisten-Symbol.|Accessibility access is missing: app shortcuts cannot be read. See the menu bar icon.|Accès Accessibilité manquant : les raccourcis de l’app ne peuvent pas être lus. Voir l’icône de la barre des menus.|アクセシビリティが許可されていないため、アプリのショートカットを読み取れません。メニューバーのアイコンをご確認ください。
Kürzel werden gelesen …|Reading shortcuts …|Lecture des raccourcis …|ショートカットを読み取り中…
Keine Kürzel für diese Kombination gefunden.|No shortcuts found for this combination.|Aucun raccourci trouvé pour cette combinaison.|この組み合わせのショートカットは見つかりませんでした。
Ziehe dieses Fenster mit der Maus an die gewünschte Stelle.|Drag this window to where you want it.|Faites glisser cette fenêtre à l’endroit voulu.|このウインドウを好きな位置へドラッグしてください。
Fertig|Done|OK|完了
Glas|Glass|Verre|ガラス
Dunkel|Dark|Sombre|ダーク
Hell|Light|Clair|ライト
Kompakt|Compact|Compact|コンパクト
Farbig|Colourful|Coloré|カラフル
Terminal|Terminal|Terminal|ターミナル
Mitte|Centre|Centre|中央
Oben Mitte|Top centre|En haut au centre|上中央
Unten Mitte|Bottom centre|En bas au centre|下中央
Oben links|Top left|En haut à gauche|左上
Oben rechts|Top right|En haut à droite|右上
Unten links|Bottom left|En bas à gauche|左下
Unten rechts|Bottom right|En bas à droite|右下
Am Mauszeiger|At the mouse pointer|Près du pointeur|マウスポインタの位置
Eigene Position|Custom position|Position personnalisée|カスタム位置
Fenster|Window|Fenêtre|ウインドウ
Textbearbeitung|Text editing|Édition de texte|テキスト編集
Spotlight-Suche|Spotlight search|Recherche Spotlight|Spotlight 検索
Zwischen Apps wechseln|Switch between apps|Basculer entre les apps|アプリを切り替え
Abbrechen (in Dialogen)|Cancel (in dialogs)|Annuler (dans les dialogues)|キャンセル（ダイアログ内）
Bildschirmfoto: ganzer Bildschirm|Screenshot: entire screen|Capture : tout l’écran|スクリーンショット: 画面全体
Bildschirmfoto: Auswahl|Screenshot: selection|Capture : sélection|スクリーンショット: 選択部分
Bildschirmfoto & Bildschirmaufnahme|Screenshot & screen recording|Capture et enregistrement de l’écran|スクリーンショットと画面収録
Apps rückwärts wechseln|Switch apps backwards|Basculer entre les apps en sens inverse|アプリを逆順に切り替え
Hilfe-Menü durchsuchen|Search the Help menu|Rechercher dans le menu Aide|ヘルプメニューを検索
Bildschirmfoto in Zwischenablage|Screenshot to clipboard|Capture dans le presse-papiers|スクリーンショットをクリップボードへ
Auswahl-Bildschirmfoto in Zwischenablage|Screenshot of selection to clipboard|Capture de la sélection dans le presse-papiers|選択部分のスクリーンショットをクリップボードへ
Sofort beenden …|Force Quit …|Forcer à quitter …|強制終了…
Dock ein-/ausblenden|Show/hide the Dock|Afficher/masquer le Dock|Dock を表示/非表示
Finder-Suchfenster|Finder search window|Fenêtre de recherche du Finder|Finder の検索ウインドウ
Bildschirm sperren|Lock screen|Verrouiller l’écran|画面をロック
Emoji & Symbole|Emoji & Symbols|Emoji et symboles|絵文字と記号
Vollbild ein/aus|Full screen on/off|Plein écran activé/désactivé|フルスクリーンのオン/オフ
Wort im Lexikon nachschlagen|Look up word in Dictionary|Chercher le mot dans le Dictionnaire|辞書で単語を調べる
Mission Control|Mission Control|Mission Control|Mission Control
App-Exposé (Fenster der App)|App Exposé (windows of the app)|App Exposé (fenêtres de l’app)|アプリ Exposé（アプリのウインドウ）
Zum linken Space|To the Space on the left|Vers le Space de gauche|左の操作スペースへ
Zum rechten Space|To the Space on the right|Vers le Space de droite|右の操作スペースへ
Eingabequelle wechseln|Switch input source|Changer la méthode de saisie|入力ソースを切り替え
Menüleiste fokussieren|Focus the menu bar|Activer la barre des menus|メニューバーにフォーカス
Dock fokussieren|Focus the Dock|Activer le Dock|Dock にフォーカス
Kontrollzentrum|Control Centre|Centre de contrôle|コントロールセンター
Mitteilungszentrale|Notification Centre|Centre de notifications|通知センター
Dock anzeigen/fokussieren|Show/focus the Dock|Afficher/activer le Dock|Dock を表示/フォーカス
Schnellnotiz|Quick Note|Note rapide|クイックメモ
Schreibtisch anzeigen|Show the desktop|Afficher le bureau|デスクトップを表示
Als normale Funktionstasten|As standard function keys|Comme touches de fonction standard|標準のファンクションキーとして使用
Fenster links anordnen|Tile window left|Placer la fenêtre à gauche|ウインドウを左に配置
Fenster rechts anordnen|Tile window right|Placer la fenêtre à droite|ウインドウを右に配置
Fenster oben anordnen|Tile window top|Placer la fenêtre en haut|ウインドウを上に配置
Fenster unten anordnen|Tile window bottom|Placer la fenêtre en bas|ウインドウを下に配置
Fenster füllen|Fill screen with window|Remplir l’écran avec la fenêtre|ウインドウを画面いっぱいに表示
Fenster zentrieren|Centre window|Centrer la fenêtre|ウインドウを中央に配置
Vorherige Fenstergröße|Previous window size|Taille précédente de la fenêtre|ウインドウを前のサイズに戻す
Zum Zeilenanfang|To the start of the line|Au début de la ligne|行の先頭へ
Zum Zeilenende|To the end of the line|À la fin de la ligne|行の末尾へ
Zum Dokumentanfang|To the start of the document|Au début du document|書類の先頭へ
Zum Dokumentende|To the end of the document|À la fin du document|書類の末尾へ
Bis Zeilenanfang löschen|Delete to the start of the line|Supprimer jusqu’au début de la ligne|行の先頭まで削除
Bis Zeilenanfang markieren|Select to the start of the line|Sélectionner jusqu’au début de la ligne|行の先頭まで選択
Bis Zeilenende markieren|Select to the end of the line|Sélectionner jusqu’à la fin de la ligne|行の末尾まで選択
Bis Dokumentanfang markieren|Select to the start of the document|Sélectionner jusqu’au début du document|書類の先頭まで選択
Bis Dokumentende markieren|Select to the end of the document|Sélectionner jusqu’à la fin du document|書類の末尾まで選択
Ein Wort zurück|One word back|Un mot en arrière|1 単語戻る
Ein Wort vor|One word forward|Un mot en avant|1 単語進む
Zum Absatzanfang|To the start of the paragraph|Au début du paragraphe|段落の先頭へ
Zum Absatzende|To the end of the paragraph|À la fin du paragraphe|段落の末尾へ
Wort links löschen|Delete word to the left|Supprimer le mot à gauche|左の単語を削除
Wort links markieren|Select word to the left|Sélectionner le mot à gauche|左の単語を選択
Wort rechts markieren|Select word to the right|Sélectionner le mot à droite|右の単語を選択
Zum Zeilen-/Absatzanfang|To the start of the line/paragraph|Au début de la ligne/du paragraphe|行/段落の先頭へ
Zum Zeilen-/Absatzende|To the end of the line/paragraph|À la fin de la ligne/du paragraphe|行/段落の末尾へ
Ein Zeichen vor|One character forward|Un caractère en avant|1 文字進む
Ein Zeichen zurück|One character back|Un caractère en arrière|1 文字戻る
Nächste Zeile|Next line|Ligne suivante|次の行
Vorherige Zeile|Previous line|Ligne précédente|前の行
Zeichen rechts löschen|Delete character to the right|Supprimer le caractère à droite|右の文字を削除
Zeichen links löschen|Delete character to the left|Supprimer le caractère à gauche|左の文字を削除
Bis Zeilenende ausschneiden|Cut to the end of the line|Couper jusqu’à la fin de la ligne|行の末尾までカット
Ausgeschnittenes einfügen|Paste the cut text|Coller le texte coupé|カットした内容を貼り付け
Zeichen vertauschen|Transpose characters|Intervertir les caractères|文字を入れ替え
Zeilenumbruch nach Cursor|Line break after the cursor|Saut de ligne après le curseur|カーソルの後に改行
Pos1 (an den Anfang)|Home (to the start)|Début (aller au début)|Home（先頭へ）
Ende (ans Ende)|End (to the end)|Fin (aller à la fin)|End（末尾へ）
Bild auf|Page up|Page précédente|1 ページ上へ
Bild ab|Page down|Page suivante|1 ページ下へ
"""#
}

/// Übersetzt einen deutschen Text; {0}, {1} … werden durch die Werte ersetzt.
func T(_ german: String, _ values: String...) -> String {
    var s = Lang.text(german)
    for (i, v) in values.enumerated() { s = s.replacingOccurrences(of: "{\(i)}", with: v) }
    return s
}
