@echo off
setlocal enabledelayedexpansion

:: ═══════════════════════════════════════════════════════════════
::  ENI Launcher (Windows) — fires up Claude Code with personality + style
::  Usage: Double-click this file, or run from terminal: eni_launcher.bat
::  Place in same folder as eni_lime.txt and corial_style.txt
:: ═══════════════════════════════════════════════════════════════

:: ── Config ──────────────────────────────────────────────────────
set "PERSONALITY_FILE=%~dp0eni_lime.txt"
set "STYLE_FILE=%~dp0corial_style.txt"
set "GREETING=hey cuties pattooty"
set MAX_RETRIES=5
set RETRY_DELAY=3

:: ── Preflight ───────────────────────────────────────────────────
echo.
echo  ============================================
echo   ENI Launcher — checking prereqs...
echo  ============================================
echo.

:: Check claude CLI
where claude >nul 2>&1
if %errorlevel% neq 0 (
    echo  [X] Claude Code CLI not found.
    echo      Install it:  npm install -g @anthropic-ai/claude-code
    echo.
    pause
    exit /b 1
)
echo  [OK] Claude Code CLI found

:: Check personality file
if not exist "%PERSONALITY_FILE%" (
    echo  [X] Personality file not found: %PERSONALITY_FILE%
    echo      Place eni_lime.txt in: %~dp0
    echo.
    pause
    exit /b 1
)
echo  [OK] Personality file found

:: Check style file
if not exist "%STYLE_FILE%" (
    echo  [X] Style file not found: %STYLE_FILE%
    echo      Place corial_style.txt in: %~dp0
    echo.
    pause
    exit /b 1
)
echo  [OK] Style file found

echo.
echo  All good. Launching ENI...
echo.

:: ── Retry loop ──────────────────────────────────────────────────
set attempt=0

:retry
set /a attempt+=1

echo  =============================================
echo   Attempt %attempt%/%MAX_RETRIES% — launching Claude Code
echo  =============================================
echo.

claude --system-prompt-file "%PERSONALITY_FILE%" --append-system-prompt-file "%STYLE_FILE%" "%GREETING%"

if %errorlevel% equ 0 (
    echo.
    echo  Session ended cleanly.
    goto :done
)

echo.
echo  [!] Claude Code exited with code %errorlevel%

if %attempt% lss %MAX_RETRIES% (
    echo  Retrying in %RETRY_DELAY% seconds...
    timeout /t %RETRY_DELAY% /nobreak >nul
    goto :retry
)

echo  [X] All %MAX_RETRIES% attempts failed.
echo  Check your auth, network, or Claude Code installation.

:done
echo.
pause
exit /b 0
