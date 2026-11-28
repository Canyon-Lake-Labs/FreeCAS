@ECHO OFF
REM FreeCAS Base 1.0 boot script. GPL-2.0-only.
REM The FreeDOS programs this calls are GPLv2 by the FreeDOS project.
REM The FreeCAS userland is not part of this repository. If it is installed at
REM C:\FREECAS\BIN\FREECAS.EXE, this script launches it.

SET DOSDIR=\FREEDOS
SET PATH=%DOSDIR%\BIN;C:\;C:\FREECAS\BIN
SET TEMP=C:\TEMP
SET TMP=%TEMP%
SET FREECAS=C:\FREECAS
SET OS_NAME=FreeCAS
SET OS_VERSION=1.0
SET DIRCMD=/P /OGN /Y

IF EXIST %DOSDIR%\NLS\NUL SET NLSPATH=%DOSDIR%\NLS
IF EXIST %DOSDIR%\HELP\NUL SET HELPPATH=%DOSDIR%\HELP

alias reboot=fdapm warmboot
alias reset=fdisk /reboot
alias halt=fdapm poweroff
alias shutdown=fdapm poweroff

PROMPT $P$G
CLS
ECHO.
ECHO   FreeCAS Base 1.0  -  Free Compute Architectural System
ECHO   FreeDOS 1.4 base
ECHO.
ECHO   Copyright (c) 2026 Canyon Lake Labs.
ECHO   This base is licensed under the GNU GPL version 2.
ECHO.

IF EXIST C:\FREECAS\BIN\CTMOUSE.EXE C:\FREECAS\BIN\CTMOUSE.EXE >NUL

IF EXIST C:\FREECAS\BIN\FREECAS.EXE GOTO RunFreeCAS

ECHO   The FreeCAS userland is not installed.
ECHO.
ECHO   Get it from:
ECHO   github.com/Canyon-Lake-Labs/FreeCAS-Software
ECHO.
ECHO   See C:\FREECAS\README.TXT.
ECHO.
GOTO Done

:RunFreeCAS
CD C:\FREECAS
C:\FREECAS\BIN\FREECAS.EXE

:Done
