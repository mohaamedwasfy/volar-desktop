; Added to electron-builder's installer (package.json "nsis.include").
;
; Up to 0.7.67 the screens' server kept a copy of every page people opened inside the install folder
; (resources\ui\.next-desktop\server\route-cache). Some of those paths are longer than the 260 characters
; Windows' installers can handle (the balance sheet's is 264), so the old version's uninstaller could not move
; them and every later version refused to install. They are only copies: deleted here, after VOLAR is
; closed and before the old version is removed, with a command that accepts long paths.

!include "getProcessInfo.nsh"
Var pid

!macro dropPageCopies DIR
  ${if} "${DIR}" != ""
    nsExec::Exec '"$CmdPath" /D /C rd /s /q "\\?\${DIR}\resources\ui\.next-desktop\server\route-cache"'
    Pop $R9
  ${endif}
!macroend

!macro customCheckAppRunning
  !insertmacro IS_POWERSHELL_AVAILABLE
  !insertmacro _CHECK_APP_RUNNING
  ; where the old version is (someone may have picked another folder this time), then this folder
  ReadRegStr $R8 SHELL_CONTEXT "${INSTALL_REGISTRY_KEY}" InstallLocation
  !insertmacro dropPageCopies "$R8"
  ReadRegStr $R8 HKEY_CURRENT_USER "${INSTALL_REGISTRY_KEY}" InstallLocation
  !insertmacro dropPageCopies "$R8"
  !insertmacro dropPageCopies "$INSTDIR"
  ClearErrors
!macroend
