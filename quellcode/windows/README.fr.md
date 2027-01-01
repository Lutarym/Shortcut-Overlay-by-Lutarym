# Shortcut Overlay pour Windows

[English](README.md) · [Deutsch](README.de.md) · **Français** · [日本語](README.ja.md)

Petite app de la zone de notification pour Windows 10/11 (x64). Maintenez brièvement **Ctrl**, **Alt** ou **Win** et une fenêtre affiche tous les raccourcis de **cette combinaison précise** :

- **Ctrl** seul n’affiche que les raccourcis Ctrl (Ctrl+C Copier, Ctrl+V Coller …), pas ceux avec Ctrl+Maj ou Ctrl+Alt.
- Si vous appuyez aussi sur **Alt**, l’affichage passe aussitôt aux raccourcis Ctrl+Alt. Il en va de même pour Win+Ctrl, Alt+Maj, etc.
- **Maj** fait partie de la combinaison, mais n’ouvre pas la fenêtre à elle seule.
- Si vous tapez un raccourci normalement (p. ex. Ctrl+C), rien n’apparaît : la fenêtre ne vient qu’après un court délai (0,6 s par défaut) et disparaît dès une autre touche ou un clic.
- Si la fenêtre a été affichée, relâcher Win ou Alt n’ouvre ni le menu Démarrer ni la barre de menus.

Équivalent Windows de la version macOS du même dépôt. Open source de **Lutarym** sous GPL-3.0.

L’app existe en allemand, anglais, français et japonais. La langue d’affichage de Windows s’applique ; pour les autres langues, l’anglais.

## Installation

Télécharger `ShortcutOverlay-Setup-<version>.exe` depuis les releases et le lancer. Aucun droit d’administrateur requis, .NET est inclus. Installation dans `%LOCALAPPDATA%\Programs\ShortcutOverlay`, avec entrée du menu Démarrer et lancement avec Windows (désactivable). Désinstallation par *Paramètres › Applications*.

L’installateur n’est pas signé. Windows SmartScreen affiche donc « Windows a protégé votre ordinateur » au premier lancement : cliquer sur **Informations complémentaires › Exécuter quand même**.

## D’où viennent les raccourcis ?

1. **Menus de l’app active** : les barres de menus Win32 classiques sont lues directement, classées par menu (Fichier, Édition …). Les entrées désactivées apparaissent estompées.
2. **Éléments de commande de l’app active** par UI Automation (raccourcis indiqués par les apps sur les boutons et entrées de menu, p. ex. « Gras (Ctrl+G) »).
3. **Listes intégrées** pour l’Explorateur de fichiers, les navigateurs (Chrome, Edge, Firefox, Brave, Opera, Vivaldi), Word, Excel, PowerPoint, Outlook, VS Code, le Bloc-notes et Teams : `src/BuiltInLists.cs`.
4. **Raccourcis Windows globaux** et raccourcis de texte généraux : également dans `src/BuiltInLists.cs`, faciles à compléter (format `modificateur|touche|description`, traductions dans `src/Lang.cs`).
5. **Caractères spéciaux avec Ctrl+Alt (AltGr)** de la disposition de clavier actuelle (en allemand par exemple Q = @, E = €, 7 = {).

## Icône de la zone de notification

Clic droit sur l’icône (sous Windows 11 éventuellement masquée derrière le ^) :

- **Délai** : immédiat, 0,3 s, 0,6 s, 1,0 s, 1,5 s
- **Position** : centre, haut, bas, gauche, droite, quatre coins, près du pointeur, position personnalisée (à définir en glissant)
- **Design** : Verre, Sombre, Clair, Compact, Coloré, Terminal
- **Déclencher avec** : Ctrl, Alt, Win activables séparément
- **Afficher** : lire les raccourcis de l’app, raccourcis Windows, raccourcis de texte, caractères spéciaux
- Lancer avec Windows, aperçu, à propos, quitter

Un double-clic sur l’icône affiche un aperçu. Les réglages se trouvent dans `%APPDATA%\ShortcutOverlay\settings.json`.

## Compiler soi-même

Prérequis : [SDK .NET 8](https://dotnet.microsoft.com/download) et [NSIS](https://nsis.sourceforge.io/) (`makensis`).

Sous Windows :

```powershell
dotnet publish src/ShortcutOverlay.csproj -c Release -r win-x64 --self-contained true -o publish
cd installer
makensis -DVERSION=1.0.0 -DSRCDIR=..\publish -DOUTFILE=..\dist\ShortcutOverlay-Setup-1.0.0.exe installer.nsi
```

Sous Linux/macOS, utiliser `./build.sh` (compilation croisée ; le SDK .NET doit contenir le paquet `Microsoft.NET.Sdk.WindowsDesktop`, comme les SDK officiels de Microsoft).

Avec GitHub Actions : le workflow `.github/workflows/build.yml` crée l’installateur à chaque push et le joint à une release pour un tag `v*`.

## Fichiers

| Fichier | Contenu |
|---|---|
| `src/App.cs` | Démarrage, hooks clavier/souris, délai, pilotage |
| `src/AppReader.cs` | Lit les menus (Win32) et éléments de commande (UI Automation) de l’app active, caractères AltGr |
| `src/BuiltInLists.cs` | Raccourcis Windows, de texte et d’apps (extensible) |
| `src/Lang.cs` | Textes en quatre langues |
| `src/Collector.cs` | Filtre selon la combinaison maintenue, supprime les doublons |
| `src/OverlayWindow.cs` | Fenêtre de l’overlay, mise en page, positions |
| `src/Themes.cs` | Les six designs |
| `src/Tray.cs` | Icône et menu de la zone de notification |
| `src/AboutWindow.cs` | Fenêtre « À propos » avec licence et avertissement |
| `installer/installer.nsi` | Installateur NSIS |

## Limites

- Beaucoup d’apps modernes (ruban Office, navigateurs, apps Electron) n’ont pas de barre de menus lisible. Des listes intégrées existent donc pour les apps connues ; pour les autres, seul ce que l’app communique par UI Automation est affiché.
- Dans les fenêtres exécutées avec des droits d’administrateur, l’app peut ne pas reconnaître les touches (limite de sécurité de Windows).
- Les raccourcis que vous avez modifiés dans Windows ou dans une app gardent leur valeur par défaut dans les listes.
- Word, Excel et PowerPoint ont des raccourcis différents selon la langue. La liste suit la langue de Windows et ne convient pas si Office fonctionne dans une autre langue.

## Avertissement

Le logiciel est fourni sans aucune garantie (voir [LICENSE](LICENSE)). L’exactitude et l’exhaustivité des raccourcis affichés ne sont pas garanties.
