param(
    [switch]$Undo,
)

$answer = Read-Host "Run e.ps1? This changes Windows settings. [Y/N]"
if ($answer -notmatch '^(?i)y(es)?$') {
    Write-Host "Cancelled." -ForegroundColor Red
    exit
}

if (-not ([System.Management.Automation.PSTypeName]'PrankNative').Type) {
    Add-Type @"
using System;
using System.Runtime.InteropServices;
public class PrankNative {
  [DllImport("user32.dll")] public static extern bool SwapMouseButton(bool swap);
  [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, IntPtr c, uint d);
}
"@
}

function Set-Reg($path, $name, $value, $type = "DWord") {
    if (-not (Test-Path $path)) { New-Item $path -Force | Out-Null }
    Set-ItemProperty $path -Name $name -Value $value -Type $type
}

$acc  = "HKCU:\Software\Microsoft\Accessibility"
$cur  = "HKCU:\Control Panel\Cursors"
$cf   = "HKCU:\Software\Microsoft\ColorFiltering"
$adv  = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"

if ($Undo) {
    Set-Reg $acc "CursorSize" 1
    Set-Reg $cur "CursorBaseSize" 32
    [PrankNative]::SystemParametersInfo(0x57, 0, [IntPtr]::Zero, 0) | Out-Null

    Set-Reg $cf "Active" 0
    [PrankNative]::SwapMouseButton($false) | Out-Null
    [PrankNative]::SystemParametersInfo(0x71, 0, [IntPtr]10, 0) | Out-Null     # pointer speed normal
    [PrankNative]::SystemParametersInfo(0x5D, 0, [IntPtr]::Zero, 0) | Out-Null # trails off
    Set-Reg $acc "TextScaleFactor" 100
    Set-Reg $adv "HideIcons" 0
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue

    Write-Host "Everything restored. Sign out and back in to finish." -ForegroundColor Green
    return
}

Set-Reg $acc "CursorSize" 15
Set-Reg $cur "CursorBaseSize" 256
[PrankNative]::SystemParametersInfo(0x57, 0, [IntPtr]::Zero, 0) | Out-Null

Set-Reg $cf "Active" 1
Set-Reg $cf "FilterType" 0
Set-Reg $cf "HotkeyEnabled" 1

[PrankNative]::SwapMouseButton($true) | Out-Null                           # swap left/right click
[PrankNative]::SystemParametersInfo(0x71, 0, [IntPtr]2, 0) | Out-Null      # slow pointer
[PrankNative]::SystemParametersInfo(0x5D, 7, [IntPtr]::Zero, 0) | Out-Null # long mouse trails
Set-Reg $acc "TextScaleFactor" 225                                          # huge text
Set-Reg $adv "HideIcons" 1                                                  # hide desktop icons
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name AppsUseLightTheme -Value 1
Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name SystemUsesLightTheme -Value 1



Write-Host "[+] done please relogin" -ForegroundColor Yellow
pause