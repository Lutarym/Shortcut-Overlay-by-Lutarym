# Shortcut Overlay by Lutarym

[English](README.md) · [Deutsch](README.de.md) · **Français** · [日本語](README.ja.md)

Petite app pour **macOS** et **Windows**. Sur Mac : maintenez brièvement **⌘ Commande**, **⌥ Option**, **⌃ Contrôle** ou **fn** et une fenêtre affiche tous les raccourcis de **cette combinaison précise**, adaptés à l’app au premier plan. Sous Windows, le principe est le même avec **Ctrl**, **Alt** et **Win** (voir [Windows](#windows)).

![Fenêtre À propos](docs/ueber-fenster.png)

## Fonctions

- **Combinaison exacte :** ⌘ seul n’affiche que les raccourcis ⌘ (⌘C, ⌘V …), pas ceux avec ⌥⌘ ou ⇧⌘. Si vous appuyez aussi sur ⌥, l’affichage passe aussitôt aux raccourcis ⌥⌘. Il en va de même pour ⌃⌘, ⌃⌥, fn, etc.
- **⇧ Maj compte aussi** (⇧⌘ affiche par exemple les raccourcis de capture d’écran), mais n’ouvre pas la fenêtre à lui seul.
- **Trois sources de raccourcis :**
  1. Barre des menus de l’app active, lue en direct par l’interface d’accessibilité et classée par menu (Fichier, Édition …)
  2. Liste des raccourcis du système (Spotlight, captures d’écran, Mission Control, navigation dans le texte …), extensible dans `macos/Sources/SystemShortcuts.swift`
  3. Caractères spéciaux avec ⌥ de votre disposition de clavier actuelle (en allemand par exemple ⌥L = @, ⌥E = €)
- **Position :** centre, haut/bas au centre, les quatre coins, près du pointeur ou une position personnalisée
- **6 designs :** Verre, Sombre, Clair, Compact, Coloré, Terminal
- **Quatre langues :** allemand, anglais, français et japonais. La langue du système s’applique ; pour les autres langues, l’anglais.
- **Ouverture à la connexion :** « Ouvrir à la connexion » dans le menu ⌘ ; l’app le demande une fois au premier lancement.
- **Délai réglable** (immédiat à 1,5 s). La fenêtre disparaît dès que vous utilisez une autre touche ou la souris : rien ne s’affiche donc quand vous tapez ⌘C normalement.

## Téléchargement

Les fichiers d’installation se trouvent sous **[Releases](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/releases)** :

| Votre ordinateur | Fichier |
|---|---|
| Apple Silicon ( › À propos de ce Mac : « Puce Apple M… ») | `ShortcutOverlay-AppleSilicon.dmg` (ou `…-app.zip`) |
| Intel ( › À propos de ce Mac : « Processeur … Intel ») | `ShortcutOverlay-Intel.dmg` (ou `…-app.zip`) |
| Windows 10/11 (x64) | `ShortcutOverlay-Setup-<version>.exe` |

Mac : ouvrir le DMG et glisser **ShortcutOverlay.app** dans le dossier **Applications**.

**L’app n’est pas notariée par Apple.** À la première ouverture, macOS signale qu’elle ne peut pas être vérifiée. Fermez alors le message, ouvrez *Réglages Système › Confidentialité et sécurité*, faites défiler vers le bas et cliquez sur **Ouvrir quand même** à côté de « ShortcutOverlay » (jusqu’à macOS 14, un clic droit sur l’app › Ouvrir fonctionne aussi).

## Autorisation Accessibilité (une seule fois)

Pour que l’app puisse reconnaître les touches et lire les menus : *Réglages Système › Confidentialité et sécurité › Accessibilité* → activer l’interrupteur de **ShortcutOverlay** (s’il n’y figure pas, glisser l’app depuis *Applications* dans la liste). Le menu de la barre des menus (icône ⌘) indique alors « ✓ Accès Accessibilité accordé ».

Après une mise à jour ou une nouvelle compilation, la signature de l’app change et macOS ne reconnaît plus l’ancienne autorisation : supprimer l’entrée avec « – » puis l’ajouter de nouveau.

## Ouverture à la connexion

Cocher ou décocher **Ouvrir à la connexion** dans le menu ⌘. L’app le demande une fois au tout premier lancement.

- **macOS 13 et ultérieur :** l’app est enregistrée comme élément d’ouverture et figure sous *Réglages Système › Général › Ouverture*. Si macOS y demande une autorisation, le menu affiche « autorisation requise … » et ouvre les réglages.
- **macOS 12 :** l’app crée (ou supprime) `~/Library/LaunchAgents/local.shortcutoverlay.plist`, qui la lance à la connexion.

Il vaut mieux activer cette option une fois l’app dans le dossier *Applications*, car son emplacement est mémorisé.

## Compiler soi-même

Nécessite Xcode ou les Command Line Tools (`xcode-select --install`). Aucun projet Xcode requis.

```bash
cd macos
./build.sh            # pour l’architecture de ce Mac → build/<arch>/ShortcutOverlay.app
./build.sh arm64      # Apple Silicon
./build-intel.sh      # Intel (x86_64), aussi sur Apple Silicon
./make-dmg.sh         # les deux versions + DMG/ZIP dans macos/dist/
```

Remarque pour Intel : les Command Line Tools actuels ne contiennent `libswiftCompatibility56` que pour arm64. `build.sh` compile donc x86_64 avec `-runtime-compatibility-version none` ; pour les Mac Intel, macOS 12.3 ou ultérieur est recommandé.

| Fichier | Contenu |
|---|---|
| `macos/Sources/main.swift` | Point d’entrée |
| `macos/Sources/AppController.swift` | Surveillance des touches, délai, menu de la barre des menus, cache |
| `macos/Sources/MenuShortcutReader.swift` | Lit les raccourcis des menus de l’app active |
| `macos/Sources/SystemShortcuts.swift` | Liste des raccourcis du système |
| `macos/Sources/KeyboardLayoutChars.swift` | Caractères spéciaux ⌥ de la disposition du clavier |
| `macos/Sources/Overlay.swift`, `Theme.swift` | Fenêtre, positions, designs |
| `macos/Sources/AboutWindow.swift` | Fenêtre À propos (version, licence, liens) |
| `macos/Sources/Lang.swift` | Textes en quatre langues |
| `macos/Sources/Models.swift`, `KeySymbols.swift` | Modèles de données, symboles des touches |

## Configuration requise

- macOS 12 (Monterey) ou version ultérieure
- Apple Silicon ou Intel (Intel : macOS 12.3 ou ultérieur recommandé)

## Confidentialité

L’autorisation Accessibilité sert **uniquement en local** : lire les menus de l’app active et reconnaître les touches de modification. L’app n’envoie **aucune donnée** et n’établit **aucune connexion réseau**.

## Limites

- L’app ne voit pas les raccourcis qu’une app ne propose pas dans sa barre des menus (par exemple les raccourcis propres à un éditeur ou à un jeu).
- Les raccourcis du système que vous avez modifiés dans les réglages apparaissent avec leur valeur par défaut.
- Certaines apps (Electron, Java) fournissent des menus incomplets par l’interface d’accessibilité.

## Windows

La version Windows (Windows 10/11, x64) se trouve dans [`windows/`](windows/) : une app de la zone de notification qui affiche les raccourcis de la combinaison exacte tant que vous maintenez **Ctrl**, **Alt** ou **Win** (Maj compte aussi). Installation avec `ShortcutOverlay-Setup-<version>.exe` depuis les releases ; détails, compilation et limites dans [`windows/README.fr.md`](windows/README.fr.md).

Le workflow GitHub [`.github/workflows/build.yml`](../.github/workflows/build.yml) crée automatiquement l’installateur Windows et les fichiers Mac et les joint à la release.

## Avertissement

Ce logiciel est fourni **sans garantie**. L’exactitude et l’exhaustivité des raccourcis affichés ne sont pas garanties. Utilisation à vos propres risques.

## Licence et auteur

Open source sous [GPL-3.0](LICENSE). © 2026 **Lutarym**.
Merci de signaler les erreurs et souhaits sous forme d’[issue](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/issues).
