@echo off
rem Drag the folder with your sounds (or videos with sound) onto this file. See README.txt in the folder above.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_sounds.ps1" "%~1"
pause
