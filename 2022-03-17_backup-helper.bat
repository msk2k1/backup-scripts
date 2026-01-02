@echo off
set userfolder=unknown
set currentdate=%date:~10,4%-%date:~4,2%-%date:~7,2%

:: setting name of user folder (this must be done manualyl for each new computer)
if "%USERDOMAIN%"=="LAPTOP-S48SODUR" (set userfolder=prima)

echo Welcome to my backup helper. It uses WinMerge and xcopy, depending on the applciation.
wmic logicaldisk get description,name
echo:
echo Make sure the backup drive is connected before proceeding.
set /p drive="Enter the letter name of the backup drive, including colon: "
echo:
echo "%drive%" is set as the backup drive.
echo "%userfolder%" is set as the personal folder name.
echo Do not proceed if the above information is false!
echo:
pause
cls

set /p docChoice="Back up docs, pics, music, and vids? y/n: "
if %docChoice%==n (goto games)
if %docChoice%==y (goto docs)
else exit

:docs
cls
:: DOCUMENTS
echo Opening Documents...
cd C:\Program Files\WinMerge
WinMergeU "C:\Users\%userfolder%\Documents\docSYNC" "%drive%\backup\computer\running\documents" /s /r /e /fl

:: PICTURES
echo Opening Pictures...
cd C:\Program Files\WinMerge
WinMergeU "C:\Users\%userfolder%\Pictures" "%drive%\backup\computer\running\pictures" /s /r /e /fl

:: MUSIC
echo Opening Music...
cd C:\Program Files\WinMerge
WinMergeU "C:\Users\%userfolder%\Music\current" "%drive%\backup\computer\running\music-lib\current" /s /r /e /fl
WinMergeU "C:\Users\%userfolder%\Music\archive" "%drive%\backup\computer\running\music-lib\archive" /s /r /e /fl

:: VIDEOS
echo Opening Videos...
cd C:\Program Files\WinMerge
WinMergeU "C:\Users\%userfolder%\Videos" "%drive%\backup\computer\running\videos" /s /r /e /fl

:games
:: MINECRAFT MAPS
set /p mcChoice="Back up Minecraft maps? (This action is done without WinMerge.) y/n: "
if %mcChoice%==y (
echo Working...
md %drive%\backup\game-files\minecraft-maps\"minecraftWorlds %currentdate%"
xcopy C:\Users\%userfolder%\AppData\Local\Packages\Microsoft.MinecraftUWP_8wekyb3d8bbwe\LocalState\games\com.mojang\minecraftWorlds %drive%\backup\game-files\minecraft-maps\"minecraftWorlds %currentdate%" /S /Y /D /Q
pause
)

:: PORTAL 2 MAPS
set /p p2Choice="Back up Portal 2 maps? (Older versions of existing files will be rewritten.) y/n: "
if %p2Choice%==y (
echo copying puzzlemaker... (files made when compiling level for playtesting)
xcopy "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\maps\puzzlemaker" "%drive%\backup\game-files\portal2-maps\%USERDOMAIN%\puzzlemaker\" /S /Y /D /Q /I
echo copying puzzles... (files required to open and edit a map)
xcopy "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\puzzles" "%drive%\backup\game-files\portal2-maps\%USERDOMAIN%\puzzles\" /S /Y /D /Q /I
echo copying workshop... (downloaded files from community workshop levels)
xcopy "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\maps\workshop" "%drive%\backup\game-files\portal2-maps\%USERDOMAIN%\workshop\" /S /Y /D /Q /I
echo portal 2 backup complete.
pause
)

echo all backups complete!
pause
exit

REM :: PORTAL 2 MAPS (OLD)set /p p2Choice="Back up Portal 2 maps? y/n: "
REM if %p2Choice%==y (
REM cd C:\Program Files\WinMerge
REM echo comparing puzzlemaker folder...
REM WinMergeU "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\maps\puzzlemaker" "%drive%\backup\game-files\portal2-maps\%USERDOMAIN%\puzzlemaker" /s /r /e /fl
REM echo comparing puzzles folder...
REM WinMergeU "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\puzzles" "%drive%\backup\game-files\portal2-maps\%USERDOMAIN%\puzzles" /s /r /e /fl
REM echo comparing workshop folder...
REM WinMergeU "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\maps\workshop" "%drive%\backup\game-files\portal2-maps\%USERDOMAIN%\workshop" /s /r /e /fl
REM )