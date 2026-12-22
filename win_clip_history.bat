:: Windows Clipboard History Collector (User Context)
:: Companion to win_IR.bat - run separately in the subject user's session
:: By Jeremy Brice
:: dfir@cyberbyteir.com
:: Updated: 2026-12-22

@echo OFF
setlocal enabledelayedexpansion

echo.
echo  ================================================================
echo   CLIPBOARD HISTORY COLLECTION - USER CONTEXT
echo  ================================================================
echo   This script must run as the subject user, NOT elevated.
echo   Clipboard history is per-user and per-session; running under
echo   any other account returns that account's data or nothing.
echo.

:: Elevation check - elevation is a FAILURE condition for this script
:: fltmc needs an elevated token and, unlike net session, does not depend on the Server service
fltmc >nul 2>&1
if %errorlevel% equ 0 (
    echo  [31m WARNING: This console is running with administrator privileges. [0m
    echo  [31m If UAC was satisfied with separate admin credentials, you are   [0m
    echo  [31m about to collect the ADMIN account's clipboard, not the subject's.[0m
    echo.
    set "e="
    set /P e=[33m Continue anyway? [Y/N]: [0m
    if /I not "!e!" EQU "Y" goto :abort
)

:: Confirm identity before proceeding
echo  Executing account : %USERDOMAIN%\%USERNAME%
:: Read through CIM: wmic is no longer installed by default on current Windows 11 releases
set "console_user="
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "(Get-CimInstance Win32_ComputerSystem).UserName" 2^>nul`) do set "console_user=%%A"
if not defined console_user set "console_user=none detected"
echo  Console user      : !console_user!
echo  Hostname          : %COMPUTERNAME%
if /I not "!console_user!"=="%USERDOMAIN%\%USERNAME%" echo  [33m WARNING: Executing account and console user do not match. [0m
echo.
set "ok="
set /P ok=[33m Is %USERDOMAIN%\%USERNAME% the account under investigation? [Y/N]: [0m
if /I not "%ok%" EQU "Y" goto :abort

:: Output location - use the same drive as win_IR.bat; this script writes its own run folder there
echo.
set /p output_drive=Drive letter for output [ex. D] (leave blank for %~d0\):
if "%output_drive%"=="" set "output_drive=%~d0"

:trim
set "LAST_CHAR=!output_drive:~-1!"
if "!LAST_CHAR!"=="\" set "output_drive=!output_drive:~0,-1!" & goto trim
if "!LAST_CHAR!"=="/" set "output_drive=!output_drive:~0,-1!" & goto trim
if "!LAST_CHAR!"==":" set "output_drive=!output_drive:~0,-1!" & goto trim

:: Each run gets its own UTC-stamped folder, so a rerun cannot overwrite or append to earlier evidence.
:: Without PowerShell the stamp comes from the local cmd clock and ends in _local
:rundir
set "run_id="
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "[DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')" 2^>nul`) do set "run_id=%%T"
if not defined run_id (
    set "run_id=%date%_%time%_local"
    for %%C in ("/" ":" "." "," " ") do set "run_id=!run_id:%%~C=-!"
)
set "output_dir=%output_drive%:\%COMPUTERNAME%\%run_id%_clipboard_%USERNAME%"
if exist "%output_dir%\" (
    timeout /t 1 /nobreak >nul 2>&1
    goto :rundir
)
set "clip_dir=%output_dir%"
set "log_file=%output_dir%\log.txt"

mkdir "%clip_dir%" 2>nul

if not exist "%clip_dir%" (
    echo  [31m ERROR: Cannot create "%clip_dir%" - check drive letter and write permissions. [0m
    goto :abort
)

>> "%log_file%" echo ==== IR Kit win_clip_history.bat ====
>> "%log_file%" echo System clock (cmd, local) : %date% %time%
>> "%log_file%" echo Log entries below are stamped in UTC unless marked local (PowerShell unavailable).
call :log "Started Clipboard acquisition as %USERDOMAIN%\%USERNAME%"
echo Hostname: %COMPUTERNAME% >> "%clip_dir%\_context.txt"
echo Executing account: %USERDOMAIN%\%USERNAME% >> "%clip_dir%\_context.txt"
echo Console user: !console_user! >> "%clip_dir%\_context.txt"
echo Collection time (UTC): !ts! >> "%clip_dir%\_context.txt"
echo Collection time (local): %date% %time% >> "%clip_dir%\_context.txt"
whoami /all >> "%clip_dir%\_context.txt" 2>&1

:: --- Registry state ---------------------------------------------------------
echo Collecting clipboard feature state
reg query "HKCU\Software\Microsoft\Clipboard" >> "%clip_dir%\clipboard_settings.txt" 2>&1

:: --- Service host PID for memory correlation --------------------------------
echo Collecting cbdhsvc process context
tasklist /svc /fi "imagename eq svchost.exe" | findstr /i cbdhsvc >> "%clip_dir%\clipboard_cbdhsvc_pid.txt" 2>&1
tasklist /fi "imagename eq rdpclip.exe" >> "%clip_dir%\clipboard_rdpclip.txt" 2>&1

:: --- Pinned items (own profile only - no admin rights) ----------------------
echo Collecting pinned clipboard items
if exist "%LOCALAPPDATA%\Microsoft\Windows\Clipboard" (
    robocopy "%LOCALAPPDATA%\Microsoft\Windows\Clipboard" "%clip_dir%\pinned" /E /COPY:DAT /R:0 /W:0 /NFL /NDL /NJH /NJS >nul 2>&1
) else (
    echo No pinned clipboard directory present for %USERNAME%. >> "%clip_dir%\clipboard_collection_log.txt"
)

:: --- Live history via WinRT -------------------------------------------------
echo.
echo  [33m Do not click away from this window during collection.       [0m
echo  [33m The WinRT API requires the calling console to be foreground. [0m
echo.
timeout /t 3 >nul

powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0TOOLS\Vol_Acquisition\Get-ClipHistory.ps1" -OutputDir "%clip_dir%" >> "%clip_dir%\clipboard_collection_log.txt" 2>&1
set "ps_rc=%errorlevel%"

if "%ps_rc%"=="0" (
    echo  [32m Clipboard history retrieved. [0m
    call :log "Clipboard history retrieved for %USERNAME%"
) else (
    echo  [31m Clipboard history NOT retrieved ^(exit %ps_rc%^). [0m
    echo  See "%clip_dir%\clipboard_collection_log.txt"
    call :log "FAILED: Clipboard history retrieval for %USERNAME% - exit code %ps_rc%, see clipboard_collection_log.txt"
)

echo.
echo  Output: %clip_dir%
call :log "Completed Clipboard acquisition"
pause
exit /b 0

:abort
echo.
echo  [31m Aborted. No data collected. [0m
pause
exit /b 1

:: call :log "message" - UTC ISO-8601 stamped entry to the console and log.txt
:log
set "msg=%~1"
set "ts="
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "[DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')" 2^>nul`) do set "ts=%%T"
if not defined ts set "ts=%date% %time% local"
echo  !ts!: !msg!
>> "%log_file%" echo !ts!: !msg!
exit /b 0
