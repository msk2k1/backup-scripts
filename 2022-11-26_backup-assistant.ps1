Function comp ([string] $path, [string] $ignorepath) {
    Write-Output "compare $($path) on $($left): and $($right): using WinMerge"
    
    #if an ignore path is specified in call, ask to ignore it or not:
    $doignore = $false
    if(-Not $ignorepath -eq "") {
        Write-Output "Ignore $($ignorepath) in compare? Y/N"
        :ignore while ($true) {
            switch ([console]::ReadKey($true).Key) {
                { $_ -eq [System.ConsoleKey]::Y } {$doignore = $true; break ignore}
                { $_ -eq [System.ConsoleKey]::N } {break ignore}
                default {Write-Output "Please specify Y/N."}
            }
        }
    }

    #test if the comparing folder exists in both directories, then run WinMerge:
    if( (Test-Path "$($left):$($path)") -And (Test-Path "$($right):$($path)") ) {
        Set-Location "C:\Program Files\WinMerge"
        if($doignore -eq $false)    {.\WinMergeU "$($left):$($path)" "$($right):$($path)" /s /r /e /fl}
        elseif($doignore -eq $true) {.\WinMergeU "$($left):$($path)" "$($right):$($path)" /s /r /e /fl /f !$ignorepath}
        
        #log in backup-log.txt:
        Set-Location $PSScriptRoot
        if($doignore -eq $false)    {Add-Content -Path .\backup-log.txt -Value "Compared $($path)"}
        elseif($doignore -eq $true) {Add-Content -Path .\backup-log.txt -Value "Compared $($path) (ignored $($ignorepath))"}
    }
    else {
        Write-Error "Directory to compare does not exist in one of the paths. Check given drive names."
    }
    Write-Output "Select a new compare or dump action, or press enter to quit:"
}

Function dump ([string] $source, [string] $ext) {
    Write-Output "dump files from $($source) to $($ext) `nDumps are sorted as such: .../<origin machine>/<dump date>. `nNow working..."

    if(Test-Path $source) {                                                         #self-check that the directory to dump exists
        mkdir "$($left):$($ext)"                                                    #dump to left directory
        Copy-Item "$($source)\*" -Destination "$($left):$($ext)" -Recurse
        mkdir "$($right):$($ext)"                                                   #dump to right directory
        Copy-Item "$($source)\*" -Destination "$($right):$($ext)" -Recurse
        
        Write-Output "Press E to manually verify created directories, or any other key to continue"
        :explore while ($true) {
            switch ([console]::ReadKey($true).Key) {
                { $_ -eq [System.ConsoleKey]::E } {
                    Start-Process "$($left):$($ext)"
                    Start-Process "$($right):$($ext)"
                    break explore
                    }
                default {break explore}
            }
        }
        
        Add-Content -Path .\backup-log.txt -Value "Dumped $($source) to $($left): and $($right):"
        if(-Not $source -Like "*Portal 2\portal2*") {Write-Output "Select a new compare or dump action, or press enter to quit:"} #source: https://lazyadmin.nl/powershell/string-contains/
    }
    else {
        Write-Error "Source folder does not exist."
    }
}

# Script starts running from here
$today = Get-Date -format "yyyy-MM-dd"
$todayTime = Get-Date -format "HH:mm"
#(Get-WMIObject win32_operatingsystem).name

Get-PSDrive -PSProvider 'FileSystem'
$left = Read-Host -Prompt "Enter name of 1st drive to compare"
$right = Read-Host -Prompt "Enter name of 2nd drive to compare"
Add-Content -Path .\backup-log.txt -Value "`n$($today) $($todayTime)`nData compared between $($left): and $($right): on $($env:USERDOMAIN)."
Write-Output "Comparing $($left): to $($right):`nSelect a compare or dump action:"

Write-Output "A. \documents\personal            F. \photos\windows"
Write-Output "B. \documents\school              G. Dump PICO-8 files"
Write-Output "C. \music-320mp3                  H. \game-files"
Write-Output "D. Dump Minecraft Bedrock saves   I. \documents\projects"
Write-Output "E. Dump Portal 2 maps             J. \accounts"
:prompt while ($true) { #source: https://stackoverflow.com/questions/65454348/how-can-i-allow-only-y-n-to-be-input-in-read-host-without-having-to-press-enter
    switch ([console]::ReadKey($true).Key) {
        { $_ -eq [System.ConsoleKey]::A } { comp "\documents\personal" }
        { $_ -eq [System.ConsoleKey]::B } { comp "\documents\school" "_past-semesters\"}
        { $_ -eq [System.ConsoleKey]::C } { comp "\music-320mp3" "_OUTBOX\" }
        { $_ -eq [System.ConsoleKey]::D } { dump "$($env:USERPROFILE)\AppData\Local\Packages\Microsoft.MinecraftUWP_8wekyb3d8bbwe\LocalState\games\com.mojang\minecraftWorlds" "\game-files\minecraft-maps\$($env:USERDOMAIN)\minecraftWorlds_$($today)" }
        { $_ -eq [System.ConsoleKey]::E } {
            Write-Output "Dumping \puzzlemaker..."
            dump "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\maps\puzzlemaker" "\game-files\portal2-maps\$($env:USERDOMAIN)\$($today)\puzzlemaker\"
            Write-Output "Dumping \puzzles..."
            dump "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\puzzles" "\game-files\portal2-maps\$($env:USERDOMAIN)\$($today)\puzzles\"
            Write-Output "Dumping \workshop..."
            dump "C:\Program Files (x86)\Steam\steamapps\common\Portal 2\portal2\maps\workshop" "\game-files\portal2-maps\$($env:USERDOMAIN)\$($today)\workshop\"
            Write-Output "Select a new compare or dump action, or press enter to quit:"
        }
        { $_ -eq [System.ConsoleKey]::F } { comp "\photos\windows" }
        { $_ -eq [System.ConsoleKey]::G } { dump "$($env:USERPROFILE)\AppData\Roaming\pico-8\carts" "\game-files\pico8-carts\$($env:USERDOMAIN)\carts_$($today)" }
        { $_ -eq [System.ConsoleKey]::H } { comp "\game-files" }
        { $_ -eq [System.ConsoleKey]::I } { comp "\documents\projects" }
        { $_ -eq [System.ConsoleKey]::J } { comp "\accounts" }
        { $_ -eq [System.ConsoleKey]::ENTER } { exit }
        default { Write-Error "Please enter a selection A-J, or enter key to quit" }
    }
}