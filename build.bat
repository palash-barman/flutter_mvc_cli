@echo off
REM ─────────────────────────────────────────────────────────────────────────
REM build.bat — Compile flutter_mvc for Windows
REM
REM Usage: Double-click or run from Command Prompt / PowerShell
REM Output: dist\flutter_mvc.exe
REM ─────────────────────────────────────────────────────────────────────────

echo → Getting dependencies...
dart pub get

if not exist dist mkdir dist

echo → Compiling for Windows...
dart compile exe bin\flutter_mvc.dart -o dist\flutter_mvc.exe

echo.
echo ✓ Done! Binary at: dist\flutter_mvc.exe
echo.
echo To use globally, copy flutter_mvc.exe to a folder in your PATH.
echo Example: C:\tools\flutter_mvc.exe
pause
