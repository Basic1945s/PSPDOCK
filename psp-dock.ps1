# PSP Dock: opens PPSSPP when a PSP is plugged in.
# If PPSSPP is not found, put its full path between the quotes below.
$CustomPath = ""

$mutex = New-Object System.Threading.Mutex($false, "PSPDockWatcher")
if (-not $mutex.WaitOne(0)) { exit }

$paths = @(
    $CustomPath,
    "$env:ProgramFiles\PPSSPP\PPSSPPWindows64.exe",
    "${env:ProgramFiles(x86)}\PPSSPP\PPSSPPWindows.exe",
    "$env:LOCALAPPDATA\Programs\PPSSPP\PPSSPPWindows64.exe"
)
$exe = $paths | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $exe) {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show("PPSSPP not found. Open psp-dock.ps1 and set CustomPath, then run install.bat again.", "PSP Dock") | Out-Null
    exit
}

$exeDir = Split-Path $exe
$pcSaves = Join-Path ([Environment]::GetFolderPath('MyDocuments')) "PPSSPP\PSP\SAVEDATA"
if (Test-Path "$exeDir\memstick\PSP") { $pcSaves = "$exeDir\memstick\PSP\SAVEDATA" }

$stateFile = "$env:LOCALAPPDATA\PSPDock\state.json"
$backupRoot = "$env:USERPROFILE\PSPDock Backups"
$popup = New-Object -ComObject WScript.Shell

function Get-Signature($dir) {
    if (-not (Test-Path -LiteralPath $dir)) { return $null }
    $lines = Get-ChildItem -LiteralPath $dir -Recurse -File -Force -ErrorAction Stop | Sort-Object FullName | ForEach-Object {
        $_.FullName.Substring($dir.Length) + ":" + (Get-FileHash -LiteralPath $_.FullName -ErrorAction Stop).Hash
    }
    if ($lines) { return ($lines -join "|") }
    return $null
}

function Get-Newest($dir) {
    (Get-ChildItem -LiteralPath $dir -Recurse -File -Force | Measure-Object LastWriteTimeUtc -Maximum).Maximum
}

function Copy-Save($from, $to, $side, $stamp) {
    if (Test-Path -LiteralPath $to) {
        $bak = "$backupRoot\$stamp\$side"
        New-Item -ItemType Directory -Force $bak -ErrorAction Stop | Out-Null
        Copy-Item -LiteralPath $to -Destination $bak -Recurse -Force -ErrorAction Stop
    }
    # Copy to a temporary folder first, so a failed copy does not damage the old save
    $tmp = Join-Path (Split-Path (Split-Path $to)) "PSPDock_tmp"
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction Stop }
    Copy-Item -LiteralPath $from -Destination $tmp -Recurse -ErrorAction Stop
    if (Test-Path -LiteralPath $to) { Remove-Item -LiteralPath $to -Recurse -Force -ErrorAction Stop }
    Move-Item -LiteralPath $tmp -Destination $to -ErrorAction Stop
}

function Sync-Saves($drive) {
    $pspSaves = "$drive\PSP\SAVEDATA"
    New-Item -ItemType Directory -Force $pspSaves, $pcSaves | Out-Null
    $state = @{}
    if (Test-Path $stateFile) {
        (Get-Content $stateFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $state[$_.Name] = $_.Value }
    }
    $stamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $names = @(Get-ChildItem -LiteralPath $pspSaves, $pcSaves -Directory | Select-Object -ExpandProperty Name | Sort-Object -Unique)
    $failed = 0
    foreach ($name in $names) {
        try {
            $psp = Join-Path $pspSaves $name
            $pc = Join-Path $pcSaves $name
            $a = Get-Signature $psp
            $b = Get-Signature $pc
            if ($a -ceq $b) { $state[$name] = $a; continue }
            if (-not $a) { $toPsp = $true }
            elseif (-not $b) { $toPsp = $false }
            elseif ($state[$name] -ceq $a) { $toPsp = $true }    # only the laptop changed
            elseif ($state[$name] -ceq $b) { $toPsp = $false }   # only the PSP changed
            else { $toPsp = (Get-Newest $pc) -gt (Get-Newest $psp) }
            if ($toPsp) { Copy-Save $pc $psp "PSP" $stamp; $state[$name] = $b }
            else { Copy-Save $psp $pc "Laptop" $stamp; $state[$name] = $a }
        } catch { $failed++ }
    }
    $state | ConvertTo-Json | Set-Content $stateFile
    if ($failed) { $popup.Popup("$failed save(s) failed to sync. Check the cable and free space.", 0, "PSP Dock", 48) | Out-Null }
    else { $popup.Popup("Saves synced.", 4, "PSP Dock", 64) | Out-Null }
}

function Find-Psp {
    Get-CimInstance Win32_LogicalDisk -Filter "DriveType=2" |
        Where-Object { Test-Path "$($_.DeviceID)\PSP" } |
        Select-Object -First 1 -ExpandProperty DeviceID
}

$wasConnected = $false
$wasRunning = $false
while ($true) {
    $drive = Find-Psp
    $running = [bool](Get-Process PPSSPPWindows* -ErrorAction SilentlyContinue)
    if ($drive -and -not $running) {
        if (-not $wasConnected) {
            Sync-Saves $drive
            Start-Process $exe -WorkingDirectory $exeDir
            $running = $true
        } elseif ($wasRunning) {
            Sync-Saves $drive
        }
    }
    $wasConnected = [bool]$drive
    $wasRunning = $running
    Start-Sleep -Seconds 3
}
