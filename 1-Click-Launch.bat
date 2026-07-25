@echo off
setlocal enableextensions enabledelayedexpansion
title Chrome Debug Launcher (Selenium)
color 0A

REM ============================================================
REM   1-CLICK SMART CHROME LAUNCHER FOR SELENIUM
REM   - Chrome kahi bhi (kisi bhi drive) install ho -> dhoondh leta hai
REM   - Khud check karta hai Google login saved hai ya nahi:
REM       * NAHI  -> bina debug port kholta hai (login persist hota hai)
REM       * HAAN  -> debug mode port 9222 pe kholta hai (automation ready)
REM   - Normal Chrome pehle se khula ho to bhi alag process banata hai
REM   - Ek baar login -> phir hamesha logged-in, dobara sign-out nahi
REM ============================================================

set "PORT=9222"
set "PROFILE=C:\selenium-chrome-profile"
set "PROFILEDIR=Profile 1"
set "URL=https://accounts.google.com"
set "COOKIES=%PROFILE%\%PROFILEDIR%\Network\Cookies"
set "CHROME="

echo(
echo   ============================================
echo     Smart Chrome Debug Launcher  (port %PORT%)
echo   ============================================
echo(
echo   [*] Chrome dhoondh raha hu...

REM ---------- Chrome detect (kisi bhi drive se) ----------
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" /ve 2^>nul ^| findstr /i "REG_SZ"') do set "CHROME=%%b"
if defined CHROME if exist "!CHROME!" goto :found
for /f "tokens=2,*" %%a in ('reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" /ve 2^>nul ^| findstr /i "REG_SZ"') do set "CHROME=%%b"
if defined CHROME if exist "!CHROME!" goto :found
for /f "delims=" %%i in ('where chrome.exe 2^>nul') do (
    set "CHROME=%%i"
    if exist "!CHROME!" goto :found
)
for %%p in (
    "%ProgramFiles%\Google\Chrome\Application\chrome.exe"
    "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
    "%LocalAppData%\Google\Chrome\Application\chrome.exe"
) do (
    if exist %%~p (
        set "CHROME=%%~p"
        goto :found
    )
)
echo   [*] Common jagah pe nahi mila, drives scan kar raha hu (thoda ruko)...
for %%d in (C D E F G H I J) do (
    if exist "%%d:\" (
        for /f "delims=" %%f in ('dir /b /s "%%d:\chrome.exe" 2^>nul ^| findstr /i /c:"\Google\Chrome\Application\chrome.exe"') do (
            set "CHROME=%%f"
            goto :found
        )
    )
)
echo(
echo   [ERROR] Chrome kahi nahi mila. Iss file me set "CHROME=..\chrome.exe" daal do.
pause
exit /b 1

:found
echo   [OK] Chrome mila: !CHROME!
echo(

REM ---------- Agar debug pehle se chal raha hai to seedha ready ----------
netstat -ano | findstr ":%PORT% " | findstr /i "LISTENING" >nul
if %errorlevel%==0 (
    echo   [INFO] Debug Chrome pehle se port %PORT% pe ready hai.
    echo   Seedha apna Selenium script chalao.
    timeout /t 4 >nul
    exit /b 0
)

REM ---------- Login saved hai ya nahi? (Google .com auth cookies check) ----------
set "LOGIN_NEEDED=1"
if not exist "%COOKIES%" (
    echo   [*] Pehli baar lag raha hai - Google login abhi baaki hai.
    goto :after_check
)

where python >nul 2>&1
if errorlevel 1 (
    REM Python nahi mila -> profile exist karta hai to maan lete hain login hai
    set "LOGIN_NEEDED=0"
    goto :after_check
)

python -c "import sqlite3,shutil,os,tempfile,sys; src=r'%COOKIES%'; sys.exit(1) if not os.path.exists(src) else None; t=os.path.join(tempfile.gettempdir(),'ckchk.db'); shutil.copy2(src,t); c=sqlite3.connect(t); rows=c.execute('select name from cookies where is_persistent=1 and host_key like ?',('%%google.com',)).fetchall(); c.close(); names=set(r[0] for r in rows); sys.exit(0 if names & set(['SID','__Secure-1PSID','__Secure-3PSID','HSID','SSID','SAPISID']) else 1)"
if errorlevel 1 (
    set "LOGIN_NEEDED=1"
) else (
    set "LOGIN_NEEDED=0"
)

:after_check

if "%LOGIN_NEEDED%"=="1" goto :loginmode
goto :debugmode


REM ===================== LOGIN MODE (pehli baar) =====================
:loginmode
echo   ----------------------------------------------------------
echo   [MODE: LOGIN]  Google login abhi saved nahi hai.
echo   ----------------------------------------------------------
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='chrome.exe'\" | Where-Object { $_.CommandLine -like '*selenium-chrome-profile*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }" >nul 2>&1
timeout /t 2 >nul

echo   [*] Chrome khol raha hu (BINA debug port) - login persist ho sake.
start "" "!CHROME!" --user-data-dir="%PROFILE%" --profile-directory="%PROFILEDIR%" --no-first-run --no-default-browser-check "%URL%"
echo(
echo   AB YE KARO:
echo     1) Khule Chrome me apne Google account se LOGIN karo.
echo     2) "Stay signed in" / "Haan" select karo agar pooche.
echo     3) Login ke baad Chrome ko X se CLOSE karo.
echo     4) Phir se YEHI launcher click karo - ab debug mode me khulega.
echo(
timeout /t 8 >nul
exit /b 0


REM ===================== DEBUG MODE (roz ka use) =====================
:debugmode
echo   ----------------------------------------------------------
echo   [MODE: DEBUG]  Google login saved hai. Automation ready.
echo   ----------------------------------------------------------
echo   [*] Debug Chrome khol raha hu (port %PORT%)...
start "" "!CHROME!" --remote-debugging-port=%PORT% --user-data-dir="%PROFILE%" --profile-directory="%PROFILEDIR%" --no-first-run --no-default-browser-check "%URL%"

set "READY="
for /l %%t in (1,1,10) do (
    if not defined READY (
        timeout /t 1 >nul
        netstat -ano | findstr ":%PORT% " | findstr /i "LISTENING" >nul
        if !errorlevel!==0 set "READY=1"
    )
)
echo(
if defined READY (
    echo   [SUCCESS] Debug Chrome ready -> 127.0.0.1:%PORT%
) else (
    echo   [WARN] Port %PORT% confirm nahi hua, thoda wait karke script chalao.
)
echo   Selenium: debuggerAddress = 127.0.0.1:%PORT%
echo(
timeout /t 6 >nul
exit /b 0
