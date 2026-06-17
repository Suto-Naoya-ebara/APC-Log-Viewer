@echo off
setlocal enabledelayedexpansion

:: Define the target directory
set "distFolder=.\NoteBookLM_DB"

:: Create the target folder if it doesn't exist
if not exist "%distFolder%" mkdir "%distFolder%"

:: Recursively loop through all .m files
for /r %%f in (*.m) do (
    
    set "fullPath=%%~dpf"
    
    :: Check if the file is already inside the distFolder to avoid infinite loops
    echo "!fullPath!" | findstr /i "%distFolder%" >nul
    if errorlevel 1 (
        
        :: Extract the parent folder name
        for %%i in ("!fullPath:~0,-1!") do set "parentDir=%%~ni"
        
        :: Combine parent folder name and file name
        set "baseName=!parentDir!_%%~nf"
        set "targetName=!baseName!.txt"
        set /a count=1

        :: If filename exists, add (n) suffix
        if exist "%distFolder%\!targetName!" (
            call :handleDuplicate "!baseName!"
        )

        :: Copy and rename the file
        copy "%%f" "%distFolder%\!targetName!" >nul
        echo Processed: %%~nxf -^> !targetName!
    )
)

echo Finish!
pause
exit /b

:: Subroutine to find a unique filename by incrementing (n)
:handleDuplicate
set "targetName=%~1(!count!).txt"
if exist "%distFolder%\!targetName!" (
    set /a count+=1
    goto :handleDuplicate
)
goto :eof