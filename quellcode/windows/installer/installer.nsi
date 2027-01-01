; Shortcut Overlay – Windows-Installer (NSIS)
; Bauen: makensis -DVERSION=1.0.0 -DSRCDIR=..\publish installer.nsi
Unicode true
!include "MUI2.nsh"
!include "Sections.nsh"

!ifndef VERSION
  !define VERSION "1.0.0"
!endif
!ifndef SRCDIR
  !define SRCDIR "..\publish"
!endif
!ifndef OUTFILE
  !define OUTFILE "ShortcutOverlay-Setup-${VERSION}.exe"
!endif

!define APPNAME "Shortcut Overlay"
!define EXENAME "ShortcutOverlay.exe"
!define PUBLISHER "Lutarym"
!define URL "https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\ShortcutOverlay"

Name "${APPNAME}"
OutFile "${OUTFILE}"
InstallDir "$LOCALAPPDATA\Programs\ShortcutOverlay"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 64
BrandingText "${APPNAME} ${VERSION} · Open Source (GPL-3.0)"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${APPNAME}"
VIAddVersionKey "CompanyName" "${PUBLISHER}"
VIAddVersionKey "FileDescription" "${APPNAME} Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "GPL-3.0, (c) 2026 ${PUBLISHER}"

!define MUI_ICON "..\src\app.ico"
!define MUI_UNICON "..\src\app.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "$(WELCOME)"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXENAME}"
!define MUI_FINISHPAGE_RUN_PARAMETERS "--first-run"
!define MUI_FINISHPAGE_RUN_TEXT "$(RUNNOW)"
!define MUI_FINISHPAGE_LINK "$(PROJECT)"
!define MUI_FINISHPAGE_LINK_LOCATION "${URL}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "..\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
; Sprache wie in Windows eingestellt, sonst die erste (Englisch)
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "German"
!insertmacro MUI_LANGUAGE "French"
!insertmacro MUI_LANGUAGE "Japanese"

LangString WELCOME ${LANG_ENGLISH} "Shortcut Overlay shows the keyboard shortcuts of the combination you are holding (Ctrl, Alt, Win, Shift).$\r$\n$\r$\nOpen source by ${PUBLISHER} under the GPL-3.0:$\r$\n${URL}$\r$\n$\r$\nThe software is provided without warranty; the shortcuts shown are not guaranteed to be correct.$\r$\n$\r$\nThe installation does not need administrator rights."
LangString RUNNOW ${LANG_ENGLISH} "Start Shortcut Overlay now"
LangString PROJECT ${LANG_ENGLISH} "Project on GitHub"
LangString SEC_MAIN ${LANG_ENGLISH} "Shortcut Overlay (required)"
LangString SEC_START ${LANG_ENGLISH} "Start menu entry"
LangString SEC_AUTO ${LANG_ENGLISH} "Start with Windows"
LangString SEC_DESK ${LANG_ENGLISH} "Desktop shortcut"
LangString DESC_MAIN ${LANG_ENGLISH} "The app itself (contains everything it needs, no .NET required)."
LangString DESC_START ${LANG_ENGLISH} "Entry in the Start menu."
LangString DESC_AUTO ${LANG_ENGLISH} "Starts Shortcut Overlay automatically when you sign in."
LangString DESC_DESK ${LANG_ENGLISH} "Shortcut on the desktop."

LangString WELCOME ${LANG_GERMAN} "Shortcut Overlay zeigt die Tastenkürzel der gerade gehaltenen Kombination (Strg, Alt, Win, Umschalt).$\r$\n$\r$\nOpen Source von ${PUBLISHER} unter der GPL-3.0:$\r$\n${URL}$\r$\n$\r$\nDie Software wird ohne Gewähr bereitgestellt; für die Richtigkeit der angezeigten Kürzel wird keine Garantie übernommen.$\r$\n$\r$\nDie Installation braucht keine Administratorrechte."
LangString RUNNOW ${LANG_GERMAN} "Shortcut Overlay jetzt starten"
LangString PROJECT ${LANG_GERMAN} "Projekt auf GitHub"
LangString SEC_MAIN ${LANG_GERMAN} "Shortcut Overlay (erforderlich)"
LangString SEC_START ${LANG_GERMAN} "Startmenü-Eintrag"
LangString SEC_AUTO ${LANG_GERMAN} "Mit Windows starten"
LangString SEC_DESK ${LANG_GERMAN} "Desktop-Verknüpfung"
LangString DESC_MAIN ${LANG_GERMAN} "Die App selbst (enthält alles Nötige, kein .NET erforderlich)."
LangString DESC_START ${LANG_GERMAN} "Eintrag im Startmenü."
LangString DESC_AUTO ${LANG_GERMAN} "Startet Shortcut Overlay automatisch bei der Anmeldung."
LangString DESC_DESK ${LANG_GERMAN} "Verknüpfung auf dem Desktop."

LangString WELCOME ${LANG_FRENCH} "Shortcut Overlay affiche les raccourcis clavier de la combinaison maintenue (Ctrl, Alt, Win, Maj).$\r$\n$\r$\nOpen source de ${PUBLISHER} sous GPL-3.0 :$\r$\n${URL}$\r$\n$\r$\nLe logiciel est fourni sans garantie ; l’exactitude des raccourcis affichés n’est pas garantie.$\r$\n$\r$\nL’installation ne nécessite pas de droits d’administrateur."
LangString RUNNOW ${LANG_FRENCH} "Lancer Shortcut Overlay maintenant"
LangString PROJECT ${LANG_FRENCH} "Projet sur GitHub"
LangString SEC_MAIN ${LANG_FRENCH} "Shortcut Overlay (obligatoire)"
LangString SEC_START ${LANG_FRENCH} "Entrée du menu Démarrer"
LangString SEC_AUTO ${LANG_FRENCH} "Lancer avec Windows"
LangString SEC_DESK ${LANG_FRENCH} "Raccourci sur le Bureau"
LangString DESC_MAIN ${LANG_FRENCH} "L’application elle-même (contient tout le nécessaire, .NET n’est pas requis)."
LangString DESC_START ${LANG_FRENCH} "Entrée dans le menu Démarrer."
LangString DESC_AUTO ${LANG_FRENCH} "Lance Shortcut Overlay automatiquement à l’ouverture de session."
LangString DESC_DESK ${LANG_FRENCH} "Raccourci sur le Bureau."

LangString WELCOME ${LANG_JAPANESE} "Shortcut Overlay は、押しているキー（Ctrl、Alt、Win、Shift）の組み合わせで使えるショートカットを表示します。$\r$\n$\r$\n${PUBLISHER} によるオープンソース（GPL-3.0）:$\r$\n${URL}$\r$\n$\r$\n本ソフトウェアは無保証で提供されます。表示されるショートカットの正確さは保証されません。$\r$\n$\r$\nインストールに管理者権限は必要ありません。"
LangString RUNNOW ${LANG_JAPANESE} "Shortcut Overlay を今すぐ起動"
LangString PROJECT ${LANG_JAPANESE} "GitHub のプロジェクト"
LangString SEC_MAIN ${LANG_JAPANESE} "Shortcut Overlay（必須）"
LangString SEC_START ${LANG_JAPANESE} "スタートメニューの項目"
LangString SEC_AUTO ${LANG_JAPANESE} "Windows と同時に起動"
LangString SEC_DESK ${LANG_JAPANESE} "デスクトップのショートカット"
LangString DESC_MAIN ${LANG_JAPANESE} "アプリ本体（必要なものをすべて含み、.NET は不要です）。"
LangString DESC_START ${LANG_JAPANESE} "スタートメニューに項目を追加します。"
LangString DESC_AUTO ${LANG_JAPANESE} "サインイン時に Shortcut Overlay を自動で起動します。"
LangString DESC_DESK ${LANG_JAPANESE} "デスクトップにショートカットを作成します。"

Function .onInit
  nsExec::Exec 'taskkill /F /IM ${EXENAME}'
FunctionEnd

Section "$(SEC_MAIN)" SecMain
  SectionIn RO
  nsExec::Exec 'taskkill /F /IM ${EXENAME}'
  Sleep 300
  SetOutPath "$INSTDIR"
  File /r "${SRCDIR}\*.*"
  File "..\LICENSE"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\ShortcutOverlay" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTKEY}" "Publisher" "${PUBLISHER}"
  WriteRegStr HKCU "${UNINSTKEY}" "URLInfoAbout" "${URL}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayIcon" "$INSTDIR\${EXENAME}"
  WriteRegStr HKCU "${UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoRepair" 1
SectionEnd

Section "$(SEC_START)" SecStart
  CreateShortcut "$SMPROGRAMS\Shortcut Overlay.lnk" "$INSTDIR\${EXENAME}"
SectionEnd

Section "$(SEC_AUTO)" SecAuto
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "ShortcutOverlay" '"$INSTDIR\${EXENAME}"'
SectionEnd

Section /o "$(SEC_DESK)" SecDesk
  CreateShortcut "$DESKTOP\Shortcut Overlay.lnk" "$INSTDIR\${EXENAME}"
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecMain} $(DESC_MAIN)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecStart} $(DESC_START)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecAuto} $(DESC_AUTO)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesk} $(DESC_DESK)
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "Uninstall"
  nsExec::Exec 'taskkill /F /IM ${EXENAME}'
  Sleep 300
  DeleteRegValue HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "ShortcutOverlay"
  DeleteRegKey HKCU "${UNINSTKEY}"
  DeleteRegKey HKCU "Software\ShortcutOverlay"
  Delete "$SMPROGRAMS\Shortcut Overlay.lnk"
  Delete "$DESKTOP\Shortcut Overlay.lnk"
  RMDir /r "$INSTDIR"
SectionEnd
