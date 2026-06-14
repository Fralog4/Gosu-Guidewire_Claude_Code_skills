@echo off
setlocal enabledelayedexpansion

echo.
echo  =======================================================
echo    Gosu Claude Skills  ^|  Setup for Windows
echo  =======================================================
echo.

REM -------------------------------------------------------
REM  Resolve the directory where this script lives
REM -------------------------------------------------------
set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

REM -------------------------------------------------------
REM  Determine target project path (arg or prompt)
REM -------------------------------------------------------
if not "%~1"=="" (
    set "TARGET=%~1"
) else (
    echo  This script installs Gosu Claude skills and agents into
    echo  your Gosu/Guidewire project's .claude directory.
    echo.
    set /p "TARGET=  Enter the path to your Gosu project: "
)

REM Remove surrounding quotes and trailing backslash
set "TARGET=%TARGET:"=%"
if "!TARGET:~-1!"=="\" set "TARGET=!TARGET:~0,-1!"

REM -------------------------------------------------------
REM  Validate target path
REM -------------------------------------------------------
if not exist "!TARGET!" (
    echo.
    echo  ERROR: The path "!TARGET!" does not exist.
    echo  Please provide a valid project directory.
    echo.
    pause
    exit /b 1
)

echo.
echo  Target project : !TARGET!
echo.

REM -------------------------------------------------------
REM  Warn if Gosu skills are already installed
REM -------------------------------------------------------
set "ALREADY_INSTALLED=false"
if exist "!TARGET!\.claude\skills\gosu-syntax"         set "ALREADY_INSTALLED=true"
if exist "!TARGET!\.claude\skills\gosu-best-practices" set "ALREADY_INSTALLED=true"

if "!ALREADY_INSTALLED!"=="true" (
    echo  WARNING: Gosu Claude skills are already installed in this project.
    set /p "CONFIRM=  Overwrite existing files? [Y/N]: "
    if /i not "!CONFIRM!"=="Y" (
        echo.
        echo  Installation cancelled.
        echo.
        pause
        exit /b 0
    )
    echo.
)

REM -------------------------------------------------------
REM  Create .claude directory structure if needed
REM -------------------------------------------------------
if not exist "!TARGET!\.claude"         mkdir "!TARGET!\.claude"
if not exist "!TARGET!\.claude\skills"  mkdir "!TARGET!\.claude\skills"
if not exist "!TARGET!\.claude\agents"  mkdir "!TARGET!\.claude\agents"

REM -------------------------------------------------------
REM  Install skills
REM -------------------------------------------------------
echo  Installing skills...

set "SKILLS_SRC=%SCRIPT_DIR%\.claude\skills"
set "INSTALL_OK=true"

for /d %%S in ("!SKILLS_SRC!\*") do (
    xcopy /E /I /Y /Q "%%S" "!TARGET!\.claude\skills\%%~nxS\" >nul 2>&1
    if !errorlevel! neq 0 (
        echo    [FAIL] %%~nxS
        set "INSTALL_OK=false"
    ) else (
        echo    [OK]   %%~nxS
    )
)

REM -------------------------------------------------------
REM  Install agents
REM -------------------------------------------------------
echo.
echo  Installing agents...

set "AGENTS_SRC=%SCRIPT_DIR%\.claude\agents"

for %%A in ("!AGENTS_SRC!\*.md") do (
    copy /Y "%%A" "!TARGET!\.claude\agents\" >nul 2>&1
    if !errorlevel! neq 0 (
        echo    [FAIL] %%~nxA
        set "INSTALL_OK=false"
    ) else (
        echo    [OK]   %%~nxA
    )
)

REM -------------------------------------------------------
REM  Summary
REM -------------------------------------------------------
echo.
if "!INSTALL_OK!"=="true" (
    echo  =======================================================
    echo    Installation complete!
    echo  =======================================================
) else (
    echo  =======================================================
    echo    Installation completed with errors.
    echo    Check the [FAIL] items above.
    echo  =======================================================
)

echo.
echo  Skills : !TARGET!\.claude\skills\
echo  Agents : !TARGET!\.claude\agents\
echo.
echo  Open your project with Claude Code to start using them.
echo.
echo  Available skills:
echo    gosu-best-practices   (always active - applied automatically)
echo    gosu-syntax           Ask: "how do I write X in Gosu?"
echo    gosu-guidewire        Ask: "PCF / entity / TypeKey / rule patterns"
echo    gosu-code-review      Ask: "review this Gosu code"
echo    gosu-xsd-types        Ask: "how do I parse XML / call a SOAP service?"
echo    gosu-test             Ask: "write a GUnit test for..."
echo.
echo  Available agents:
echo    gosu-reviewer         Deep code review with confidence scoring
echo    gosu-guidewire-expert Guidewire architecture and design advice
echo.
pause
endlocal
