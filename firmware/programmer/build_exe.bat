@echo off
rem Builds dist\bluty-programmer.exe. Run it on Windows, with Python 3.14 on the PATH
rem (python.org's installer, "Add python.exe to PATH").
setlocal
cd /d "%~dp0"

if not exist .venv-build (
    python -m venv .venv-build || goto :error
)
.venv-build\Scripts\python -m pip install -r requirements.txt pyinstaller==6.22.3 || goto :error
.venv-build\Scripts\python -m PyInstaller --noconfirm --clean bluty-programmer.spec || goto :error

echo.
echo Ready: dist\bluty-programmer.exe
exit /b 0

:error
echo.
echo The program couldn't be built.
exit /b 1
