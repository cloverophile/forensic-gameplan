$toolArsenal = 'C:\Users\Administrator\Desktop\Start Here\Tools\ZimmermanTools\net6'
$RegripperPath = "C:\Users\Administrator\Desktop\Start Here\Tools\Registry Analysis\RegRipper3.0"

$MFTECmd   = "$toolArsenal\MFTECmd.exe"
$EvtxECmd  = "$toolArsenal\EvtxECmd\EvtxECmd.exe"
$PECmd     = "$toolArsenal\PECmd.exe"

$workingDir = 'forensic-gameplan'
$MEMORY_FILE_PATH = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\memory.raw'
$MFT_FILE_PATH = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\$MFT'
$USN_JOURNAL_PATH = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\$Extend\$J'
$PowerShellLogs = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\Windows\System32\winevt\Logs\Microsoft-Windows-PowerShell%4Operational.evtx'
$SysmonLogs = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\Windows\System32\winevt\Logs\Microsoft-Windows-Sysmon%4Operational.evtx'
$SecurityLogs = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\Windows\System32\winevt\Logs\Security.evtx'
$SystemLogs = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\Windows\System32\winevt\Logs\System.evtx'
$RegistryPath = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\Windows\System32\config'
$UserDirectory = 'C:\Users\Administrator\Desktop\Start Here\Artifacts\C\Users\Administrator'
$PrefetchDirectory = "C:\Users\Administrator\Desktop\Start Here\Artifacts\C\Windows\Prefetch"

function Test-PathContinue ($path, $name) {
    if (!(Test-Path -Path $path)) {
        Write-Host "WARNING:  $name file not found → $path" -ForegroundColor Yellow
    }
}

Test-PathContinue $MFTECmd "MFTECmd.exe"
Test-PathContinue $EvtxECmd "EvtxECmd.exe"
Test-PathContinue $PECmd "PECmd.exe"
Test-PathContinue $MEMORY_FILE_PATH "Memory"
Test-PathContinue $MFT_FILE_PATH "$MFT"
Test-PathContinue $USN_JOURNAL_PATH "$J"
Test-PathContinue $PowerShellLogs "PowerShell-Operational.evtx"
Test-PathContinue $SysmonLogs "Sysmon.evtx"
Test-PathContinue $SecurityLogs "Security.evtx"
Test-PathContinue $SystemLogs "System.evtx"
Test-PathContinue "$RegistryPath\SAM" "SAM Hive"
Test-PathContinue "$RegistryPath\SYSTEM" "SYSTEM Hive"
Test-PathContinue "$RegistryPath\SECURITY" "SECURITY Hive"
Test-PathContinue "$RegistryPath\SOFTWARE" "SOFTWARE Hive"
Test-PathContinue "$UserDirectory\NTUSER.DAT" "NTUSER.DAT Hive"

New-Item -ItemType Directory -Path "C:\$workingDir" -Force | Out-Null

if (Test-Path $MEMORY_FILE_PATH) {
    Copy-Item -Path $MEMORY_FILE_PATH -Destination "C:\$workingDir\memory.raw" -Force
    Write-Host "`n Memory Dump copied successfully." -ForegroundColor Green
}

if (Test-Path $MFT_FILE_PATH) {
    Copy-Item -Path $MFT_FILE_PATH -Destination "C:\$workingDir\$MFT" -Force
    & $MFTECmd -f "C:\$workingDir\$MFT" --csv "C:\$workingDir\" --csvf "mft.csv" *> $null
    Write-Host "`n MFT File processed successfully." -ForegroundColor Green
}

if (Test-Path $USN_JOURNAL_PATH) {
    & $MFTECmd -f $USN_JOURNAL_PATH --csv "C:\$workingDir\" --csvf "usn.csv" *> $null
    Write-Host "`n USN Journal processed successfully." -ForegroundColor Green
}

if (Test-Path $PowerShellLogs) {
    Copy-Item -Path $PowerShellLogs -Destination "C:\$workingDir\PowerShell-Operational.evtx" -Force
    & $EvtxECmd -f $PowerShellLogs --csv "C:\$workingDir\" --csvf "PowerShell-Operational.csv" *> $null
    Write-Host "`n PowerShell logs processed successfully." -ForegroundColor Green
}
if (Test-Path $SysmonLogs) {
    Copy-Item -Path $SysmonLogs -Destination "C:\$workingDir\Sysmon.evtx" -Force
    & $EvtxECmd -f $SysmonLogs --csv "C:\$workingDir\" --csvf "Sysmon.csv" *> $null
    Write-Host "`n Sysmon logs processed successfully." -ForegroundColor Green
}
if (Test-Path $SecurityLogs) {
    Copy-Item -Path $SecurityLogs -Destination "C:\$workingDir\Security.evtx" -Force
    & $EvtxECmd -f $SecurityLogs --csv "C:\$workingDir\" --csvf "Security.csv" *> $null
    Write-Host "`n Security logs processed successfully." -ForegroundColor Green
}
if (Test-Path $SystemLogs) {
    Copy-Item -Path $SystemLogs -Destination "C:\$workingDir\System.evtx" -Force
    & $EvtxECmd -f $SystemLogs --csv "C:\$workingDir\" --csvf "System.csv" *> $null
    Write-Host "`n System logs processed successfully." -ForegroundColor Green
} 

if (Test-Path "$RegistryPath\SAM")      { Copy-Item "$RegistryPath\SAM"      "C:\$workingDir\SAM"      -Force }
if (Test-Path "$RegistryPath\SYSTEM")   { Copy-Item "$RegistryPath\SYSTEM"   "C:\$workingDir\SYSTEM"   -Force }
if (Test-Path "$RegistryPath\SECURITY") { Copy-Item "$RegistryPath\SECURITY" "C:\$workingDir\SECURITY" -Force }
if (Test-Path "$RegistryPath\SOFTWARE") { Copy-Item "$RegistryPath\SOFTWARE" "C:\$workingDir\SOFTWARE" -Force }

if (Test-Path "$UserDirectory\NTUSER.DAT") {
    Copy-Item "$UserDirectory\NTUSER.DAT" "C:\$workingDir\NTUSER.DAT" -Force
}

if (Test-Path "$RegripperPath\rip.exe") {
    Get-ChildItem $RegistryPath -Recurse | Where-Object {
        $_.Extension -eq "" -and  
        $_.Name -notmatch '\.LOG\d*$' -and  
        $_.Name -notmatch '\.txt$' 
    } | ForEach-Object {
        $hivePath = $_.FullName
        $hive = $_.Name
        $out = "C:\$workingDir\registry-$hive.txt"
        if (Test-Path $hivePath) {
            & "$RegripperPath\rip.exe" -r $hivePath -a  | Out-File -FilePath $out -Encoding ascii
        }
    }
    Write-Host "`n Registry hives processed successfully."
} else {
    Write-Host "`n RegRipper rip.exe not found → Skipping registry ripping stage" -ForegroundColor Yellow
}

if (Test-Path $PECmd) {
    New-Item -ItemType Directory -Path "C:\$workingDir\Prefetch" -Force | Out-Null
    Get-ChildItem -Path $PrefetchDirectory -Filter *.pf | ForEach-Object {
        $pf = $_.FullName
        $filename = $_.Name
        if (Test-Path $pf) {
            & $PECmd -f $pf --csv "C:\$workingDir\Prefetch" --csvf "$filename.csv"
        } else {
            Write-Host "`n Prefetch file missing → $pf (skipping)" -ForegroundColor Yellow
        }
    }
    Write-Host "`n Prefetch files processed successfully."
} else {
    Write-Host "PECmd.exe not found → Skipping prefetch parsing stage" -ForegroundColor Yellow
}

Write-Host "`n Script completed — Outputs stored in → C:\$workingDir" -ForegroundColor Green
