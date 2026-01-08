@echo off
cd /d "%~dp0"

echo.
echo ========================================
echo   Autonomous Coding Agent
echo ========================================
echo.

REM Check if Codex CLI is installed
where codex >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Codex CLI not found
    echo.
    echo Please install Codex CLI first:
    echo   https://platform.openai.com/docs/codex/cli
    echo.
    echo Then run this script again.
    echo.
    pause
    exit /b 1
)

echo [OK] Codex CLI found

REM Check if user has credentials (check for ~/.codex/.credentials.json or OPENAI_API_KEY)
set "CODEX_CREDS=%USERPROFILE%\.codex\.credentials.json"
if exist "%CODEX_CREDS%" (
    echo [OK] Codex credentials found
    goto :setup_venv
)

if not "%OPENAI_API_KEY%"=="" (
    echo [OK] OPENAI_API_KEY found
    goto :setup_venv
)

REM No credentials - prompt user to login
echo [!] Not authenticated with Codex
echo.
echo Set OPENAI_API_KEY or run 'codex login' to authenticate.
echo Codex CLI will open a browser window to sign in.
echo.
set /p "LOGIN_CHOICE=Would you like to run 'codex login' now? (y/n): "

if /i "%LOGIN_CHOICE%"=="y" (
    echo.
    echo Running 'codex login'...
    echo Complete the login in your browser, then return here.
    echo.
    call codex login

    REM Check if login succeeded
    if exist "%CODEX_CREDS%" (
        echo.
        echo [OK] Login successful!
        goto :setup_venv
    ) else (
        echo.
        echo [ERROR] Login failed or was cancelled.
        echo Please try again.
        pause
        exit /b 1
    )
) else (
    echo.
    echo Please set OPENAI_API_KEY or run 'codex login' manually, then try again.
    pause
    exit /b 1
)

:setup_venv
echo.

REM Check if venv exists, create if not
if not exist "venv\Scripts\activate.bat" (
    echo Creating virtual environment...
    python -m venv venv
)

REM Activate the virtual environment
call venv\Scripts\activate.bat

REM Install dependencies
echo Installing dependencies...
pip install -r requirements.txt --quiet

REM Run the app
python start.py
