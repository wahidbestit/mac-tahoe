# Tahoe11 - terapkan tema (wallpaper, suara, animasi, taskbar, shortcut Dock/Kamera/Player)
# Dipakai oleh mode tanpa-install ulang DAN login pertama ISO hasil builder.
param(
    [string]$BaseDir = (Split-Path $PSScriptRoot -Parent),
    [ValidateSet('Gelap','Cerah')][string]$Mode = 'Gelap',
    [switch]$Silent
)
$ErrorActionPreference = 'Continue'
function Info($m) { if (-not $Silent) { Write-Host $m -ForegroundColor Cyan } }

$wallName = if ($Mode -eq 'Gelap') { 'Tahoe11-Gelap.jpg' } else { 'Tahoe11-Cerah.jpg' }
$wall = Join-Path $BaseDir "assets\wallpapers\$wallName"
$lock = Join-Path $BaseDir 'assets\wallpapers\Tahoe11-LayarKunci.jpg'
$snd  = Join-Path $BaseDir 'assets\sounds'

# --- Wallpaper desktop ---
if (Test-Path $wall) {
    Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name Wallpaper -Value $wall
    Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name WallpaperStyle -Value '10'  # Fill
    Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name TileWallpaper -Value '0'
    Add-Type -Namespace Tahoe11 -Name Native -MemberDefinition `
        '[DllImport("user32.dll", CharSet=CharSet.Auto)] public static extern int SystemParametersInfo(int a,int b,string c,int d);' `
        -ErrorAction SilentlyContinue
    try { [Tahoe11.Native]::SystemParametersInfo(20, 0, $wall, 3) | Out-Null } catch {}
    Info "Wallpaper dipasang: $wallName"
}

# --- Layar kunci (PersonalizationCSP: resmi hanya Pro/Education/Enterprise; di Home mungkin diabaikan) ---
if (Test-Path $lock) {
    try {
        $csp = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP'
        if (-not (Test-Path $csp)) { New-Item $csp -Force | Out-Null }
        Set-ItemProperty $csp -Name LockScreenImagePath   -Value $lock
        Set-ItemProperty $csp -Name LockScreenImageUrl    -Value $lock
        Set-ItemProperty $csp -Name LockScreenImageStatus -Value 1 -Type DWord
        Info 'Gambar layar kunci dipasang (di Windows Home mungkin perlu diatur manual: Pengaturan > Personalisasi > Layar kunci).'
    } catch { Info 'Layar kunci tidak bisa diatur otomatis (perlu admin / edisi Pro). Atur manual di Pengaturan > Personalisasi > Layar kunci.' }
}

# --- Mode gelap/terang, transparansi, aksen, animasi halus ---
$pers = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
if (-not (Test-Path $pers)) { New-Item $pers -Force | Out-Null }
$light = if ($Mode -eq 'Cerah') { 1 } else { 0 }
Set-ItemProperty $pers -Name AppsUseLightTheme    -Value $light -Type DWord
Set-ItemProperty $pers -Name SystemUsesLightTheme  -Value $light -Type DWord
Set-ItemProperty $pers -Name EnableTransparency    -Value 1 -Type DWord
Set-ItemProperty $pers -Name ColorPrevalence       -Value 0 -Type DWord
$dwm = 'HKCU:\Software\Microsoft\Windows\DWM'
Set-ItemProperty $dwm -Name AccentColor   -Value (-680437) -Type DWord  # aksen biru 0xFFF59E0B (ABGR, bentuk signed)
Set-ItemProperty $dwm -Name ColorizationColor -Value (-1003852299) -Type DWord  # 0xC42A6DF5 signed
$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty $adv -Name TaskbarAl          -Value 1 -Type DWord  # taskbar di tengah
Set-ItemProperty $adv -Name TaskbarDa          -Value 0 -Type DWord  # Widgets mati
Set-ItemProperty $adv -Name TaskbarMn          -Value 0 -Type DWord  # Chat/Teams mati
Set-ItemProperty $adv -Name TaskbarAnimations  -Value 1 -Type DWord
Set-ItemProperty $adv -Name ListviewAlphaSelect -Value 1 -Type DWord
Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name MenuShowDelay -Value '80'
Set-ItemProperty 'HKCU:\Control Panel\Desktop\WindowMetrics' -Name MinAnimate -Value '1'
$search = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'
if (Test-Path $search) { Set-ItemProperty $search -Name SearchboxTaskbarMode -Value 1 -Type DWord } # ikon pencarian saja
Info 'Mode warna, transparansi kaca, animasi, dan taskbar tengah diterapkan.'

# --- Suara orisinil Tahoe11 ---
$map = @{
    'WindowsLogon'    = 'Tahoe11-Startup.wav'
    'SystemNotification' = 'Tahoe11-Notifikasi.wav'
    'Notification.Default' = 'Tahoe11-Notifikasi.wav'
    'SystemAsterisk'  = 'Tahoe11-Notifikasi.wav'
    'SystemExclamation' = 'Tahoe11-Error.wav'
    'SystemHand'      = 'Tahoe11-Error.wav'
    'EmptyRecycleBin' = 'Tahoe11-Sampah.wav'
    'MenuCommand'     = 'Tahoe11-Klik.wav'
}
foreach ($ev in $map.Keys) {
    $p = "HKCU:\AppEvents\Schemes\Apps\.Default\$ev\.Current"
    if (-not (Test-Path $p)) { New-Item $p -Force | Out-Null }
    $f = Join-Path $snd $map[$ev]
    if (Test-Path $f) { Set-ItemProperty $p -Name '(default)' -Value $f }
}
try { Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation' `
        -Name DisableStartupSound -Value 0 -Type DWord -ErrorAction Stop } catch {}
Info 'Suara startup/notifikasi/error/sampah dipasang.'

# --- Shortcut Desktop + Start Menu: Dock, Kamera, Player ---
$edge = @("$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
          "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
$shell = New-Object -ComObject WScript.Shell
$targets = @(
    @{ Name = 'Tahoe11 Dock';   Target = 'powershell.exe';
       Args = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$BaseDir\scripts\Dock.ps1`" -BaseDir `"$BaseDir`"" },
    @{ Name = 'Tahoe Kamera';   Target = if ($edge) { $edge } else { "$BaseDir\apps\TahoeCamera.html" };
       Args = if ($edge) { "--app=`"file:///$(($BaseDir + '\apps\TahoeCamera.html') -replace '\\','/')`"" } else { '' } },
    @{ Name = 'Tahoe Player';   Target = if ($edge) { $edge } else { "$BaseDir\apps\TahoePlayer.html" };
       Args = if ($edge) { "--app=`"file:///$(($BaseDir + '\apps\TahoePlayer.html') -replace '\\','/')`"" } else { '' } }
)
foreach ($dir in @([Environment]::GetFolderPath('Desktop'),
                   (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'))) {
    foreach ($t in $targets) {
        $lnk = $shell.CreateShortcut((Join-Path $dir "$($t.Name).lnk"))
        $lnk.TargetPath = $t.Target; $lnk.Arguments = $t.Args
        $lnk.WorkingDirectory = $BaseDir; $lnk.Description = $t.Name
        $lnk.Save()
    }
}
Info 'Shortcut Tahoe11 Dock, Tahoe Kamera, dan Tahoe Player dibuat di Desktop & Start Menu.'

# --- Matikan saran/iklan untuk pengguna ini ---
$content = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
if (-not (Test-Path $content)) { New-Item $content -Force | Out-Null }
foreach ($n in 'SubscribedContent-338387Enabled','SubscribedContent-338388Enabled',
               'SubscribedContent-338389Enabled','SubscribedContent-338393Enabled',
               'SubscribedContent-353694Enabled','SubscribedContent-353696Enabled',
               'SilentInstalledAppsEnabled','ContentDeliveryAllowed','OemPreInstalledAppsEnabled',
               'PreInstalledAppsEnabled','SoftLandingEnabled','RotatingLockScreenEnabled') {
    Set-ItemProperty $content -Name $n -Value 0 -Type DWord
}
$copilot = 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot'
if (-not (Test-Path $copilot)) { New-Item $copilot -Force | Out-Null }
Set-ItemProperty $copilot -Name TurnOffWindowsCopilot -Value 1 -Type DWord

if (-not $Silent) {
    Write-Host ''
    Write-Host 'Selesai. Jika taskbar/warna belum berubah, keluar-masuk (sign out/in) sekali.' -ForegroundColor Green
    Write-Host 'Klik dua kali "Tahoe11 Dock" di Desktop untuk dock kaca di bawah layar.'
}
