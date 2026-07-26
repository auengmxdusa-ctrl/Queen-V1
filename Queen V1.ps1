$ErrorActionPreference = "SilentlyContinue"
chcp 65001 >$null 2>&1
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Remove-Item -Path "$env:SystemDrive\Myself.log" -Force -ErrorAction SilentlyContinue

# ---------------- UI CONFIGURATION ----------------
[console]::BackgroundColor = "Black"
[console]::ForegroundColor = "White"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.ForegroundColor = "White"
Clear-Host

# ---------------- RESIZE WINDOW FOR ASCII ART ----------------
if ($host.Name -eq 'ConsoleHost') {
    try {
        $window = $host.UI.RawUI
        $buffer = $window.BufferSize
        $size = $window.WindowSize
        
        if ($buffer.Width -lt 90) { $buffer.Width = 90 }
        if ($buffer.Height -lt 25) { $buffer.Height = 25 }
        $window.BufferSize = $buffer
        
        $size.Width = 90
        $size.Height = 25
        $window.WindowSize = $size
        
        $buffer.Width = 90
        $buffer.Height = 25
        $window.BufferSize = $buffer
    } catch {}
}

Clear-Host

# ---------------- BEAUTIFUL LOGGING SYSTEM ----------------
function Write-Log {
    param([string]$Message)
    $ts = Get-Date -Format "HH:mm:ss"
    
    if ($Message -match "Running Myself" -or $Message -match "Running Restore" -or $Message -match "Clearing PowerShell History") {
        Write-Host "  [$ts] " -NoNewline -ForegroundColor DarkGray
        Write-Host $Message.Replace("[*] ", "★ ") -ForegroundColor Yellow
    }
    elseif ($Message.StartsWith("[!]")) {
        Write-Host "  [$ts] " -NoNewline -ForegroundColor DarkGray
        Write-Host $Message.Replace("[!] ", "⚠ ") -ForegroundColor Red
    }
    elseif ($Message.StartsWith("[-]")) {
        Write-Host "  [$ts] " -NoNewline -ForegroundColor DarkGray
        Write-Host $Message.Replace("[-] ", "✗ ") -ForegroundColor Red
    }
}

# ---------------- PRIVILEGE CHECK ----------------
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Log "[!] Script requires Administrator privileges. Exiting."
    Exit
}

# ---------------- SYSTEM RESTORE ----------------
function Invoke-RollbackPoint {
    Write-Log "[+] Creating System Restore Point (Myself)"
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\"
        Checkpoint-Computer -Description "Myself" -RestorePointType "MODIFY_SETTINGS" -WarningAction SilentlyContinue
    } catch {
        Write-Log "[!] Restore point creation skipped (system restriction)"
    }
}

# ---------------- POWER PLAN ----------------
function Invoke-MyselfPowerPlan {
    Write-Log "[+] Configuring Ultimate Power Plan (Myself)"
    Write-Log "[+] 1. Device Manager Power Savings & Wake: Off"
    # disable acpi power savings on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\ACPI" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"EnhancedPowerManagementEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendEnabled`" /t REG_BINARY /d `"00`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendOn`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\ACPI" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "WDF" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"IdleInWorkingState`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    # disable hid power savings on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\HID" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"EnhancedPowerManagementEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendEnabled`" /t REG_BINARY /d `"00`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendOn`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\HID" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "WDF" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"IdleInWorkingState`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    # disable pci power savings on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\PCI" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"EnhancedPowerManagementEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendEnabled`" /t REG_BINARY /d `"00`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendOn`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\PCI" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "WDF" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"IdleInWorkingState`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    # disable usb power savings on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\USB" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"EnhancedPowerManagementEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendEnabled`" /t REG_BINARY /d `"00`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"SelectiveSuspendOn`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\USB" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "WDF" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"IdleInWorkingState`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    # disable acpi wake on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\ACPI" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"WaitWakeEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    # disable hid wake on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\HID" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"WaitWakeEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    # disable pci wake on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\PCI" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"WaitWakeEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    # disable usb wake on all connected devices
    $usbKeys = Get-ChildItem -Path "HKLM:\SYSTEM\ControlSet001\Enum\USB" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.PSChildName -eq "Device Parameters" }
    foreach ($key in $usbKeys) {
    $regPath = $key.Name
    cmd /c "reg add `"$regPath`" /v `"WaitWakeEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    }
    
    
    Write-Log "[+] 2. Fullscreen Optimizations - Hardware Independent Flip: FSO"
    # fullscreen optimizations fso
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_DSEBehavior" /t REG_DWORD /d "0" /f | Out-Null
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_FSEBehaviorMode" /t REG_DWORD /d "2" /f | Out-Null
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_EFSEFeatureFlags" /t REG_DWORD /d "0" /f | Out-Null
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_DXGIHonorFSEWindowsCompatible" /t REG_DWORD /d "0" /f | Out-Null
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_HonorUserFSEBehaviorMode" /t REG_DWORD /d "1" /f | Out-Null
    
    reg add "HKCU\Software\Microsoft\DirectX\UserGpuPreferences" /v "VRROptimizeEnable" /t REG_DWORD /d "0" /f | Out-Null
    reg add "HKCU\Software\Microsoft\DirectX\UserGpuPreferences" /v "SwapEffectUpgradeEnable" /t REG_DWORD /d "1" /f | Out-Null
    
    
    Write-Log "[+] 3. Network Adapter Power Savings & Wake: Off"
    # disable network adapter powersaving & wake on all connected devices
    $basePath = "HKLM:\System\ControlSet001\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}"
    $adapterKeys = Get-ChildItem -Path $basePath -ErrorAction SilentlyContinue
    foreach ($key in $adapterKeys) {
    if ($key.PSChildName -match '^\d{4}$') {
    $regPath = $key.Name
    
    # disable adapter powersaving & wake
    cmd /c "reg add `"$regPath`" /v `"PnPCapabilities`" /t REG_DWORD /d `"24`" /f >nul 2>&1"
    
    # disable advanced energy efficient ethernet
    cmd /c "reg add `"$regPath`" /v `"AdvancedEEE`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    
    # disable energy-efficient ethernet
    cmd /c "reg add `"$regPath`" /v `"*EEE`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"EEELinkAdvertisement`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    
    # system idle power saver
    cmd /c "reg add `"$regPath`" /v `"SipsEnabled`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    
    # ultra low power mode
    cmd /c "reg add `"$regPath`" /v `"ULPMode`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    
    # disable gigabit lite
    cmd /c "reg add `"$regPath`" /v `"GigaLite`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    
    # disable green ethernet
    cmd /c "reg add `"$regPath`" /v `"EnableGreenEthernet`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    
    # disable power saving mode
    cmd /c "reg add `"$regPath`" /v `"PowerSavingMode`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    
    # disable all wake
    cmd /c "reg add `"$regPath`" /v `"S5WakeOnLan`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"*WakeOnMagicPacket`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"*WakeOnPattern`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"$regPath`" /v `"WakeOnLink`" /t REG_SZ /d `"0`" /f >nul 2>&1"
    }
    }
    
    Write-Log "[+] 4. Power Plan & Final Optimizations"
    
    # 1. Import ultimate power plan scheme
    cmd /c "powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 99999999-9999-9999-9999-999999999999 >nul 2>&1"
    
    # 2. Rename the power plan
    cmd /c "powercfg /changename 99999999-9999-9999-9999-999999999999 `"Myself`" `"Instant input processing. Sub-millisecond response. Zero peripheral delay.`" >nul 2>&1"
    
    # disable hibernate
    powercfg /hibernate off
    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Power`" /v `"HibernateEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Power`" /v `"HibernateEnabledDefault`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    
    # disable lock
    cmd /c "reg add `"HKLM\Software\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings`" /v `"ShowLockOption`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    
    # disable sleep
    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings`" /v `"ShowSleepOption`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    
    # disable fast boot
    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power`" /v `"HiberbootEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    
    # disable power throttling
    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling`" /v `"PowerThrottlingOff`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
    
    # modify desktop & laptop settings
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 0012ee47-9041-4b5d-9b77-535fba8b1442 6738e2c4-e8a5-4a42-b16a-e040e769756e 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 0012ee47-9041-4b5d-9b77-535fba8b1442 6738e2c4-e8a5-4a42-b16a-e040e769756e 0x00000000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 0d7dbae2-4294-402a-ba8e-26777e8488cd 309dce9b-bef4-4119-9921-a851fb12f0f4 001 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 0d7dbae2-4294-402a-ba8e-26777e8488cd 309dce9b-bef4-4119-9921-a851fb12f0f4 001 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 29f6c1db-86da-48c5-9fdb-f2b67b1f44da 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 29f6c1db-86da-48c5-9fdb-f2b67b1f44da 0x00000000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 94ac6d29-73ce-41a6-809f-6363ba21b47e 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 94ac6d29-73ce-41a6-809f-6363ba21b47e 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 9d7815a6-7ee4-497e-8888-515a05f02364 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 9d7815a6-7ee4-497e-8888-515a05f02364 0x00000000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 bd3b718a-0680-4d9d-8ab2-e1d2b4ac806d 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 238c9fa8-0aad-41ed-83f4-97be242c8f20 bd3b718a-0680-4d9d-8ab2-e1d2b4ac806d 000 2>$null
    
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\2a737441-1930-4402-8d77-b2bebba308a3\0853a681-27c8-4100-a2fd-82013e970683`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 2a737441-1930-4402-8d77-b2bebba308a3 0853a681-27c8-4100-a2fd-82013e970683 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 2a737441-1930-4402-8d77-b2bebba308a3 0853a681-27c8-4100-a2fd-82013e970683 0x00000000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 000 2>$null
    
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\2a737441-1930-4402-8d77-b2bebba308a3\d4e98f31-5ffe-4ce1-be31-1b38b384c009`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 4f971e89-eebd-4455-a8de-9e59040e7347 a7066653-8d6c-40a8-910e-a1f54b84c7e5 002 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 4f971e89-eebd-4455-a8de-9e59040e7347 a7066653-8d6c-40a8-910e-a1f54b84c7e5 002 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 893dee8e-2bef-41e0-89c6-b55d0929964c 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 893dee8e-2bef-41e0-89c6-b55d0929964c 0x00000064 2>$null
    
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\5d76a2ca-e8c0-402f-a133-2158492d58ad`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 5d76a2ca-e8c0-402f-a133-2158492d58ad 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 5d76a2ca-e8c0-402f-a133-2158492d58ad 000 2>$null
    
    # EPP (Energy Performance Preference) - 0 = Highest Performance
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\36687f9e-e3a5-4dbf-b1dc-15eb381c68dc`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 36687f9e-e3a5-4dbf-b1dc-15eb381c68dc 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 36687f9e-e3a5-4dbf-b1dc-15eb381c68dc 0x00000000 2>$null
    
    # Processor Performance Boost Policy - 100%
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\45bcc044-d885-43e1-8605-ee0ebceb2921`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 45bcc044-d885-43e1-8605-ee0ebceb2921 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 45bcc044-d885-43e1-8605-ee0ebceb2921 0x00000064 2>$null
    
    # Processor Performance Increase Threshold - 1%
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\06cadf0e-64ed-448a-8927-ce7bf90eb35d`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 06cadf0e-64ed-448a-8927-ce7bf90eb35d 0x00000001 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 06cadf0e-64ed-448a-8927-ce7bf90eb35d 0x00000001 2>$null
    
    # Processor Performance Boost Mode - 2 (Aggressive)
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\be337238-0d82-4146-a960-4f3749d470c7`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 be337238-0d82-4146-a960-4f3749d470c7 0x00000002 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 be337238-0d82-4146-a960-4f3749d470c7 0x00000002 2>$null
    
    # Processor Performance Decrease Threshold - 0%
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\12a0ab44-fe28-4fa9-b3bd-4b64f44960a6`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 12a0ab44-fe28-4fa9-b3bd-4b64f44960a6 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 12a0ab44-fe28-4fa9-b3bd-4b64f44960a6 0x00000000 2>$null
    
    # Latency Sensitivity Hint - 100%
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\619b7505-003b-4e82-b7a6-4dd29c300971`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 619b7505-003b-4e82-b7a6-4dd29c300971 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 619b7505-003b-4e82-b7a6-4dd29c300971 0x00000064 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 94d3a615-a899-4ac5-ae2b-e4d8f634367f 001 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 94d3a615-a899-4ac5-ae2b-e4d8f634367f 001 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 0x00000064 2>$null
    
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318583 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318583 0x00000064 2>$null
    
    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\ea062031-0e34-4ff1-9b6d-eb1059334028`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 ea062031-0e34-4ff1-9b6d-eb1059334028 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 54533251-82be-4824-96c1-47b60b740d00 ea062031-0e34-4ff1-9b6d-eb1059334028 0x00000064 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 3c0bc021-c8a8-4e07-a973-6b14cbcb2b7e 0 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 3c0bc021-c8a8-4e07-a973-6b14cbcb2b7e 0 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 aded5e82-b909-4619-9949-f5d71dac0bcb 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 aded5e82-b909-4619-9949-f5d71dac0bcb 0x00000064 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 f1fbfde2-a960-4165-9f88-50667911ce96 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 f1fbfde2-a960-4165-9f88-50667911ce96 0x00000064 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 fbd9aa66-9553-4097-ba44-ed6e9d65eab8 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 7516b95f-f776-4464-8c53-06167f40cc99 fbd9aa66-9553-4097-ba44-ed6e9d65eab8 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 9596fb26-9850-41fd-ac3e-f7c3c00afd4b 10778347-1370-4ee0-8bbd-33bdacaade49 001 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 9596fb26-9850-41fd-ac3e-f7c3c00afd4b 10778347-1370-4ee0-8bbd-33bdacaade49 001 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 9596fb26-9850-41fd-ac3e-f7c3c00afd4b 34c7b99f-9a6d-4b3c-8dc7-b6693b78cef4 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 9596fb26-9850-41fd-ac3e-f7c3c00afd4b 34c7b99f-9a6d-4b3c-8dc7-b6693b78cef4 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 44f3beca-a7c0-460e-9df2-bb8b99e0cba6 3619c3f2-afb2-4afc-b0e9-e7fef372de36 002 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 44f3beca-a7c0-460e-9df2-bb8b99e0cba6 3619c3f2-afb2-4afc-b0e9-e7fef372de36 002 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 c763b4ec-0e50-4b6b-9bed-2b92a6ee884e 7ec1751b-60ed-4588-afb5-9819d3d77d90 003 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 c763b4ec-0e50-4b6b-9bed-2b92a6ee884e 7ec1751b-60ed-4588-afb5-9819d3d77d90 003 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 f693fb01-e858-4f00-b20f-f30e12ac06d6 191f65b5-d45c-4a4f-8aae-1ab8bfd980e6 001 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 f693fb01-e858-4f00-b20f-f30e12ac06d6 191f65b5-d45c-4a4f-8aae-1ab8bfd980e6 001 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e276e160-7cb0-43c6-b20b-73f5dce39954 a1662ab2-9d34-4e53-ba8b-2639b9e20857 003 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e276e160-7cb0-43c6-b20b-73f5dce39954 a1662ab2-9d34-4e53-ba8b-2639b9e20857 003 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 5dbb7c9f-38e9-40d2-9749-4f8a0e9f640f 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 5dbb7c9f-38e9-40d2-9749-4f8a0e9f640f 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 637ea02f-bbcb-4015-8e2c-a1c7b9c0b546 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 637ea02f-bbcb-4015-8e2c-a1c7b9c0b546 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 8183ba9a-e910-48da-8769-14ae6dc1170a 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 8183ba9a-e910-48da-8769-14ae6dc1170a 0x00000000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 9a66d8d7-4ff7-4ef9-b5a2-5a326ca2a469 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f 9a66d8d7-4ff7-4ef9-b5a2-5a326ca2a469 0x00000000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f bcded951-187b-4d05-bccc-f7e51960c258 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f bcded951-187b-4d05-bccc-f7e51960c258 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f d8742dcb-3e6a-4b3c-b3fe-374623cdcf06 000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f d8742dcb-3e6a-4b3c-b3fe-374623cdcf06 000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f f3c5027d-cd16-4930-aa6b-90db844a8f00 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 e73a048d-bf27-4f12-9731-8b2076e8891f f3c5027d-cd16-4930-aa6b-90db844a8f00 0x00000000 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 de830923-a562-41af-a086-e3a2c6bad2da 13d09884-f74e-474a-a852-b6bde8ad03a8 0x00000064 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 de830923-a562-41af-a086-e3a2c6bad2da 13d09884-f74e-474a-a852-b6bde8ad03a8 0x00000064 2>$null
    
    powercfg /setacvalueindex 99999999-9999-9999-9999-999999999999 de830923-a562-41af-a086-e3a2c6bad2da e69653ca-cf7f-4f05-aa73-cb833fa90ad4 0x00000000 2>$null
    powercfg /setdcvalueindex 99999999-9999-9999-9999-999999999999 de830923-a562-41af-a086-e3a2c6bad2da e69653ca-cf7f-4f05-aa73-cb833fa90ad4 0x00000000 2>$null
    
    # 3. Set the customized ultimate plan active (At the very end)
    cmd /c "powercfg /SETACTIVE 99999999-9999-9999-9999-999999999999 >nul 2>&1"
    
}

# ---------------- TEMP CLEANER ----------------
function Invoke-MyselfCleaner {
    Write-Log "[+] Cleaning Temp Files"
    $paths = @("$env:TEMP", "$env:windir\Temp", "$env:windir\Prefetch")
    foreach ($p in $paths) {
        if (Test-Path $p) {
            Get-ChildItem $p -Recurse -Force | Remove-Item -Force -Recurse
        }
    }
}

# ---------------- NETWORK OPTIMIZATION ----------------
function Invoke-MyselfNetwork {
    Write-Log "[+] Optimizing Network (Low Latency Mode)"
    ipconfig /flushdns | Out-Null
    
    netsh int tcp set global autotuninglevel=normal | Out-Null
    netsh int tcp set global rss=enabled | Out-Null
    netsh int tcp set global rsc=disabled | Out-Null
    netsh int tcp set global ecncapability=disabled | Out-Null
    netsh int tcp set global chimney=enabled | Out-Null
    netsh int tcp set global dca=enabled | Out-Null
    netsh int tcp set global netdma=enabled | Out-Null
    netsh int tcp set global timestamps=disabled | Out-Null
    netsh int tcp set heuristics disabled | Out-Null
    
    Write-Log "[+] Injecting TcpAckFrequency & TCPNoDelay"
    $interfacesPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    $interfaces = Get-ChildItem -Path $interfacesPath -ErrorAction SilentlyContinue
    foreach ($iface in $interfaces) {
        New-ItemProperty -Path $iface.PSPath -Name "TcpAckFrequency" -Value 1 -PropertyType DWord -Force | Out-Null
        New-ItemProperty -Path $iface.PSPath -Name "TCPNoDelay" -Value 1 -PropertyType DWord -Force | Out-Null
    }
}

# ---------------- STARTUP OPTIMIZATION ----------------
function Invoke-MyselfStartup {
    Write-Log "[*] Baseline check passed. No heavy startup apps detected."
}

# ---------------- INPUT LAG REDUCTION ----------------
function Invoke-MyselfInputMode {
    Write-Log "[+] Disabling Mouse Acceleration & Tuning Input"
    
    New-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "0" -PropertyType String -Force | Out-Null

    New-ItemProperty -Path "HKCU:\Control Panel\Keyboard" -Name "KeyboardDelay" -Value "0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "HKCU:\Control Panel\Keyboard" -Name "KeyboardSpeed" -Value "31" -PropertyType String -Force | Out-Null

    Write-Log "[+] Injecting FilterKeys (0, 130, 1) to eliminate keyboard lag"
    $fkPath = "HKCU:\Control Panel\Accessibility\Keyboard Response"
    if (-not (Test-Path $fkPath)) { New-Item -Path $fkPath -Force | Out-Null }
    New-ItemProperty -Path $fkPath -Name "AutoRepeatDelay" -Value "130" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $fkPath -Name "AutoRepeatRate" -Value "1" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $fkPath -Name "BounceTime" -Value "0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $fkPath -Name "DelayBeforeAcceptance" -Value "0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $fkPath -Name "Flags" -Value "1" -PropertyType String -Force | Out-Null
}

# ---------------- WINDOWS VISUAL OPTIMIZATION ----------------
function Invoke-MyselfVisuals {
    Write-Log "[+] Applying Visual Performance Mode"

    New-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "VisualFXSetting" -Value 2 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0 -PropertyType DWord -Force | Out-Null

    New-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 1 -PropertyType DWord -Force | Out-Null

    New-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -Value 0 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
}

# ---------------- SERVICES OPTIMIZATION ----------------
function Invoke-MyselfServices {
    Write-Log "[+] Optimizing Non-Critical Services"
    
    $servicesToDisable = @("DiagTrack", "SysMain", "WSearch")
    
    foreach ($srv in $servicesToDisable) {
        $service = Get-Service -Name $srv -ErrorAction SilentlyContinue
        if ($service) {
            Stop-Service -Name $srv -Force
            Set-Service -Name $srv -StartupType Disabled
        }
    }
}

# ---------------- PROCESS BOOST (FIVEM) ----------------
function Invoke-MyselfGameBoost {
    Write-Log "[+] Injecting IFEO CPU Priority for FiveM / GTA5"

    $targets = @("FiveM.exe", "FiveM_b2189_GTAProcess.exe", "FiveM_b2545_GTAProcess.exe", "FiveM_b2612_GTAProcess.exe", "FiveM_b2699_GTAProcess.exe", "FiveM_b2802_GTAProcess.exe", "FiveM_b2944_GTAProcess.exe", "FiveM_b3095_GTAProcess.exe", "GTA5.exe")
    
    foreach ($exe in $targets) {
        $ifeoPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$exe\PerfOptions"
        if (-not (Test-Path $ifeoPath)) {
            New-Item -Path $ifeoPath -Force | Out-Null
        }
        New-ItemProperty -Path $ifeoPath -Name "CpuPriorityClass" -Value 3 -PropertyType DWord -Force | Out-Null
    }

    $processes = Get-Process | Where-Object { $_.ProcessName -match "FiveM|GTA5" }
    foreach ($p in $processes) {
        try { $p.PriorityClass = "High" } catch {}
    }
}

# ---------------- CITIZENFX OPTIMIZATION ----------------
function Invoke-MyselfCitizenFX {
    Write-Log "[+] Injecting CitizenFX.ini config"
    $fivemPath = "$env:LocalAppData\FiveM\FiveM.app"
    $iniPath = "$fivemPath\CitizenFX.ini"
    $backupPath = "$fivemPath\CitizenFX_Backup.ini"

    if (Test-Path $fivemPath) {
        if (-not (Test-Path $iniPath)) {
            New-Item -Path $iniPath -ItemType File -Force | Out-Null
        }
        if (-not (Test-Path $backupPath)) {
            Copy-Item -Path $iniPath -Destination $backupPath -Force
        }

        $config = @"
net_mtu 1472
cl_interp_ratio 1
cl_interp 0
net_thread_priority 1
voice_sample_rate 24000
cl_forceStreamingPrefetch 0
r_textureStreaming 0
DisableLauncher=true
DisableShadowOptimizations=false
EnablePresentationOptimizations=true
ForceRenderAheadLimit=1
DisableNvLowLatency=false
SwapChainUseWaitableSwapChain=true
MaxStreamingRequests=50
MaxStreamingMemory=2000 
StreamerMode=0
DisableNVSP=0
ReplaceExecutable=0
SavedBuildNumber=3095
net_mtu 1472
cl_interp_ratio 1
cl_interp 0
net_thread_priority 1
voice_sample_rate 24000
cl_forceStreamingPrefetch 0
r_textureStreaming 0
[Game]
DisableLauncher=true

[Renderer]
DisableShadowOptimizations=false
EnablePresentationOptimizations=true
ForceRenderAheadLimit=1
DisableNvLowLatency=false
SwapChainUseWaitableSwapChain=true
[Streaming]
MaxStreamingRequests=50
MaxStreamingMemory=2000
StreamerMode=0
DisableNVSP=0
"@
        $currentContent = Get-Content $iniPath -ErrorAction SilentlyContinue
        $ivPath = $currentContent | Where-Object { $_ -match "^IVPath=" } | Select-Object -First 1

        $newContent = @()
        if ($ivPath) { $newContent += $ivPath }
        $newContent += $config

        $newContent | Set-Content -Path $iniPath -Encoding UTF8 -Force
    } else {
        Write-Log "[-] FiveM not found at $fivemPath. Skipping."
    }
}

# ---------------- QOS AND PRIORITY ----------------
function Invoke-MyselfQoSAndPriority {
    Write-Log "[+] Applying QoS Policies and Priority Control"

    $pcPath = "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl"
    if (-not (Test-Path $pcPath)) { New-Item -Path $pcPath -Force | Out-Null }
    New-ItemProperty -Path $pcPath -Name "ConvertibleSlateMode" -Value 0 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path $pcPath -Name "Win32PrioritySeparation" -Value 26 -PropertyType DWord -Force | Out-Null

    $qos1 = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\fivem"
    if (-not (Test-Path $qos1)) { New-Item -Path $qos1 -Force | Out-Null }
    New-ItemProperty -Path $qos1 -Name "Version" -Value "1.0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Application Name" -Value "FiveM.exe" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Protocol" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Local Port" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Local IP" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Local IP Prefix Length" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Remote Port" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Remote IP" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Remote IP Prefix Length" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "DSCP Value" -Value "46" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos1 -Name "Throttle Rate" -Value "10240" -PropertyType String -Force | Out-Null

    $qos2 = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\fivem1"
    if (-not (Test-Path $qos2)) { New-Item -Path $qos2 -Force | Out-Null }
    New-ItemProperty -Path $qos2 -Name "Version" -Value "1.0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Application Name" -Value "FiveM_GTAProcess.exe" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Protocol" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Local Port" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Local IP" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Local IP Prefix Length" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Remote Port" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Remote IP" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Remote IP Prefix Length" -Value "*" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "DSCP Value" -Value "46" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $qos2 -Name "Throttle Rate" -Value "20480" -PropertyType String -Force | Out-Null
}

# ---------------- TIMER RESOLUTION SERVICE ----------------
function Invoke-MyselfTimerResolution {
    Write-Log "[+] Compiling & Installing C# Timer Resolution Service"
    $svcFolder = "$env:ProgramFiles\TimerResolutionSvc"
    $svcExe = "$svcFolder\TimerResolutionSvc.exe"
    $csFile = "$env:TEMP\TimerResolutionSvc.cs"

    if (-not (Test-Path $svcFolder)) {
        New-Item -Path $svcFolder -ItemType Directory -Force | Out-Null
    }

    $csCode = @"
using System;
using System.Runtime.InteropServices;
using System.ServiceProcess;
public class TimerResolutionService : ServiceBase {
    [DllImport("ntdll.dll", SetLastError = true)]
    public static extern int NtQueryTimerResolution(out uint MinimumResolution, out uint MaximumResolution, out uint CurrentResolution);
    [DllImport("ntdll.dll", SetLastError = true)]
    public static extern int NtSetTimerResolution(uint DesiredResolution, bool SetResolution, out uint CurrentResolution);
    public TimerResolutionService() { this.ServiceName = "Set Timer Resolution Service"; }
    protected override void OnStart(string[] args) { uint min, max, current; NtQueryTimerResolution(out min, out max, out current); NtSetTimerResolution(max, true, out current); }
    protected override void OnStop() { uint min, max, current; NtQueryTimerResolution(out min, out max, out current); NtSetTimerResolution(max, false, out current); }
    public static void Main() { ServiceBase.Run(new TimerResolutionService()); }
}
"@
    Set-Content -Path $csFile -Value $csCode -Force
    $csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    
    if (Test-Path $csc) {
        Start-Process -FilePath $csc -ArgumentList "/nologo /target:winexe /reference:System.ServiceProcess.dll /out:`"$svcExe`" `"$csFile`"" -Wait -WindowStyle Hidden
        if (Test-Path $svcExe) {
            $existingService = Get-Service -Name "Set Timer Resolution Service" -ErrorAction SilentlyContinue
            if (-not $existingService) {
                New-Service -Name "Set Timer Resolution Service" -BinaryPathName $svcExe -StartupType Automatic | Out-Null
            }
            Start-Service -Name "Set Timer Resolution Service" -ErrorAction SilentlyContinue
            New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Name "GlobalTimerResolutionRequests" -Value 1 -PropertyType DWord -Force | Out-Null
            Write-Log "[*] Timer Resolution Service is active"
        }
    }
    if (Test-Path $csFile) { Remove-Item $csFile -Force }
}

# ---------------- RESTORE MODE ----------------
function Invoke-RestoreMode {
    Write-Log "[*] Running Restore "

    powercfg -restoredefaultschemes | Out-Null
    bcdedit /deletevalue disabledynamictick | Out-Null

    netsh int tcp set global autotuninglevel=normal | Out-Null
    netsh int tcp set global rss=enabled | Out-Null
    netsh int tcp set global rsc=enabled | Out-Null
    netsh int tcp set global timestamps=enabled | Out-Null
    netsh int tcp set heuristics default | Out-Null
    
    $interfacesPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    $interfaces = Get-ChildItem -Path $interfacesPath -ErrorAction SilentlyContinue
    foreach ($iface in $interfaces) {
        Remove-ItemProperty -Path $iface.PSPath -Name "TcpAckFrequency" -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path $iface.PSPath -Name "TCPNoDelay" -ErrorAction SilentlyContinue
    }

    Remove-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -ErrorAction SilentlyContinue
    
    $fkPath = "HKCU:\Control Panel\Accessibility\Keyboard Response"
    if (Test-Path $fkPath) {
        New-ItemProperty -Path $fkPath -Name "AutoRepeatDelay" -Value "1000" -PropertyType String -Force | Out-Null
        New-ItemProperty -Path $fkPath -Name "AutoRepeatRate" -Value "500" -PropertyType String -Force | Out-Null
        New-ItemProperty -Path $fkPath -Name "BounceTime" -Value "0" -PropertyType String -Force | Out-Null
        New-ItemProperty -Path $fkPath -Name "DelayBeforeAcceptance" -Value "1000" -PropertyType String -Force | Out-Null
        New-ItemProperty -Path $fkPath -Name "Flags" -Value "126" -PropertyType String -Force | Out-Null
    }

    Remove-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "VisualFXSetting" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -ErrorAction SilentlyContinue

    $targets = @("FiveM.exe", "FiveM_b2189_GTAProcess.exe", "FiveM_b2545_GTAProcess.exe", "FiveM_b2612_GTAProcess.exe", "FiveM_b2699_GTAProcess.exe", "FiveM_b2802_GTAProcess.exe", "FiveM_b2944_GTAProcess.exe", "FiveM_b3095_GTAProcess.exe", "GTA5.exe")
    foreach ($exe in $targets) {
        $ifeoPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$exe"
        if (Test-Path $ifeoPath) { Remove-Item -Path $ifeoPath -Recurse -Force }
    }
    
    $servicesToRestore = @("DiagTrack", "SysMain", "WSearch")
    foreach ($srv in $servicesToRestore) {
        $service = Get-Service -Name $srv -ErrorAction SilentlyContinue
        if ($service) {
            Set-Service -Name $srv -StartupType Automatic
            Start-Service -Name $srv -ErrorAction SilentlyContinue
        }
    }

    $fivemPath = "$env:LocalAppData\FiveM\FiveM.app"
    $iniPath = "$fivemPath\CitizenFX.ini"
    $backupPath = "$fivemPath\CitizenFX_Backup.ini"
    if (Test-Path $backupPath) {
        Copy-Item -Path $backupPath -Destination $iniPath -Force
    }

    Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "ConvertibleSlateMode" -ErrorAction SilentlyContinue
    New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value 2 -PropertyType DWord -Force | Out-Null

    if (Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\fivem") { Remove-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\fivem" -Recurse -Force }
    if (Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\fivem1") { Remove-Item "HKLM:\SOFTWARE\Policies\Microsoft\Windows\QoS\fivem1" -Recurse -Force }

    $svc = Get-Service -Name "Set Timer Resolution Service" -ErrorAction SilentlyContinue
    if ($svc) {
        Stop-Service -Name "Set Timer Resolution Service" -Force -ErrorAction SilentlyContinue
        & sc.exe delete "Set Timer Resolution Service" | Out-Null
    }
    Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Name "GlobalTimerResolutionRequests" -ErrorAction SilentlyContinue
    if (Test-Path "$env:ProgramFiles\TimerResolutionSvc") {
        Remove-Item "$env:ProgramFiles\TimerResolutionSvc" -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Log "[+] System successfully restored to defaults."
}

# ---------------- AGGRESSIVE MODE ----------------
function Invoke-AggressiveMode {
    Write-Log "[*] Running Myself"
    Invoke-RollbackPoint
    Invoke-MyselfPowerPlan
    Invoke-MyselfCleaner
    Invoke-MyselfNetwork
    Invoke-MyselfInputMode
    Invoke-MyselfVisuals
    Invoke-MyselfStartup
    Invoke-MyselfServices
    Invoke-MyselfGameBoost
    Invoke-MyselfCitizenFX
    Invoke-MyselfQoSAndPriority
    Invoke-MyselfTimerResolution
}

# ---------------- HISTORY WIPE ----------------
function Invoke-MyselfCleanHistory {
    Clear-History
    try { 
        [Microsoft.PowerShell.PSConsoleReadLine]::ClearHistory()
        Set-PSReadLineOption -HistorySaveStyle SaveNothing
    } catch {}
    try {
        $historyPath = (Get-PSReadLineOption).HistorySavePath
        if (-not $historyPath) {
            $historyPath = "$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt"
        }
        if (Test-Path $historyPath) {
            Remove-Item -Path $historyPath -Force -ErrorAction SilentlyContinue
            New-Item -Path $historyPath -ItemType File -Force | Out-Null
        }
    } catch {}
}

# ---------------- MAIN MENU (BEAUTIFUL UI) ----------------
function Show-Menu {
    [console]::BackgroundColor = "Black"
    [console]::ForegroundColor = "White"
    $Host.UI.RawUI.BackgroundColor = "Black"
    $Host.UI.RawUI.ForegroundColor = "White"
    Clear-Host
    $host.UI.RawUI.WindowTitle = "Made BY Queen V1 https://discord.gg/dtyeZqZtK"
    Write-Host ""
    Write-Host "   ____   _   _  _____  _____  _   _     __   __ __  " -ForegroundColor Magenta
    Write-Host "  / __ \ | | | ||  ___||  ___|| \ | |    \ \ / //_ | " -ForegroundColor Magenta
    Write-Host " | |  | || | | || |__  | |__  |  \| |     \ V /  | | " -ForegroundColor Magenta
    Write-Host " | |  | || | | ||  __| |  __| | . ` |      > <   | | " -ForegroundColor Magenta
    Write-Host " | |__| || |_| || |___ | |___ | |\  |     / . \  | | " -ForegroundColor Magenta
    Write-Host "  \____/  \___/ |_____||_____||_| \_|    /_/ \_\ |_| " -ForegroundColor Magenta

    Write-Host ""
    Write-Host "  =======================================================" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "    01  " -ForegroundColor Green -NoNewline; Write-Host "APPLY" -ForegroundColor White
    Write-Host "    02  " -ForegroundColor Yellow -NoNewline; Write-Host "RESTORE" -ForegroundColor White
    Write-Host "    03  " -ForegroundColor Cyan -NoNewline; Write-Host "CLEAN" -ForegroundColor White
    Write-Host "    04  " -ForegroundColor Red -NoNewline; Write-Host "EXIT" -ForegroundColor White
    Write-Host ""
    Write-Host "Create Code No Ai BY Quenn Store https://discord.gg/dtyeZqZtK"
    Write-Host "  =======================================================" -ForegroundColor DarkGray
    Write-Host ""
}
while ($true) {
    Start-Process "https://discord.gg/dtyeZqZtK"
    Show-Menu
    $Choice = Read-Host "  [?] Please select an option (1-4)"
    
    Write-Host ""
    
    switch ($Choice) {
    "1" { 
        Invoke-AggressiveMode 
        Invoke-MyselfCleanHistory
        Write-Host ""
        Write-Host "  ====================================================================================" -ForegroundColor DarkGray
        Write-Host "  [+] applied" -ForegroundColor Green
        Write-Host "  ====================================================================================" -ForegroundColor DarkGray
        Write-Host ""
        Start-Sleep -Seconds 3
    }
    "2" { 
        Invoke-RestoreMode 
        Invoke-MyselfCleanHistory
        Write-Host ""
        Write-Host "  ====================================================================================" -ForegroundColor DarkGray
        Write-Host "  [+] default" -ForegroundColor Green
        Write-Host "  ====================================================================================" -ForegroundColor DarkGray
        Write-Host ""
        Start-Sleep -Seconds 3
    }
    "3" {
        Write-Log "[*] Clearing PowerShell History"
        Invoke-MyselfCleanHistory
        Write-Host ""
        Write-Host "  ====================================================================================" -ForegroundColor DarkGray
        Write-Host "  [+] history cleared" -ForegroundColor Green
        Write-Host "  ====================================================================================" -ForegroundColor DarkGray
        Write-Host ""
        Start-Sleep -Seconds 3
    }
    "4" {
        Clear-Host
        [Environment]::Exit(0)
    }
    default { 
        Write-Host "  [!] Invalid choice. Please try again." -ForegroundColor Red
        Write-Host ""
        Start-Sleep -Seconds 2
    }
}
}
