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
BrandingText "${APPNAME} ${VERSION} · Open Source (MIT)"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${APPNAME}"
VIAddVersionKey "CompanyName" "${PUBLISHER}"
VIAddVersionKey "FileDescription" "${APPNAME} Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "MIT License, (c) 2026 ${PUBLISHER}"

!define MUI_ICON "..\src\app.ico"
!define MUI_UNICON "..\src\app.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "Shortcut Overlay zeigt die Tastenkürzel der gerade gehaltenen Kombination (Strg, Alt, Win, Umschalt).$\r$\n$\r$\nOpen Source von ${PUBLISHER} unter der MIT-Lizenz:$\r$\n${URL}$\r$\n$\r$\nDie Software wird ohne Gewähr bereitgestellt; für die Richtigkeit der angezeigten Kürzel wird keine Garantie übernommen.$\r$\n$\r$\nDie Installation braucht keine Administratorrechte."
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXENAME}"
!define MUI_FINISHPAGE_RUN_PARAMETERS "--first-run"
!define MUI_FINISHPAGE_RUN_TEXT "Shortcut Overlay jetzt starten"
!define MUI_FINISHPAGE_LINK "Projekt auf GitHub"
!define MUI_FINISHPAGE_LINK_LOCATION "${URL}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "..\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "German"

Function .onInit
  nsExec::Exec 'taskkill /F /IM ${EXENAME}'
FunctionEnd

Section "Shortcut Overlay (erforderlich)" SecMain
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

Section "Startmenü-Eintrag" SecStart
  CreateShortcut "$SMPROGRAMS\Shortcut Overlay.lnk" "$INSTDIR\${EXENAME}"
SectionEnd

Section "Mit Windows starten" SecAuto
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "ShortcutOverlay" '"$INSTDIR\${EXENAME}"'
SectionEnd

Section /o "Desktop-Verknüpfung" SecDesk
  CreateShortcut "$DESKTOP\Shortcut Overlay.lnk" "$INSTDIR\${EXENAME}"
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecMain} "Die App selbst (enthält alles Nötige, kein .NET erforderlich)."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecStart} "Eintrag im Startmenü."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecAuto} "Startet Shortcut Overlay automatisch bei der Anmeldung."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesk} "Verknüpfung auf dem Desktop."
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
