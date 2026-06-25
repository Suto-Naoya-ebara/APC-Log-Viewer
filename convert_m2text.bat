@echo off
cd /d "%~dp0"
if not exist txt mkdir txt

for /r %%F in (*.m) do (
    if not "%%~dpF"=="%~dp0txt\" (
        copy "%%F" "%~dp0txt\%%~nF.txt" >nul
    )
)

echo DONE!
pause