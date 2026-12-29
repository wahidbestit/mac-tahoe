# ============================================================================
# Tahoe11 Lite Builder v1.0
# Membuat ISO Windows 11 ramping (gaya XLite) + tampilan kaca ala macOS Tahoe
# dari ISO RESMI Windows 11 milik Anda sendiri (unduh dari Microsoft).
# Skrip ini TIDAK mengandung Windows/Apple; semua aset Tahoe11 orisinil.
# Jalankan sebagai Administrator. Lihat Tahoe11-Lite-Panduan.md
# ============================================================================
param(
    [string]$IsoPath,
    [string]$OutputIso,
    [ValidateSet('Lite','Extreme')][string]$Profile,
    [int]$EditionIndex = 0,
    [ValidateSet('Gelap','Cerah')][string]$Mode = 'Gelap',
    [string]$WorkDir
)
$ErrorActionPreference = 'Stop'
$BaseDir = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'BloatList.ps1')

function Say($m, $c = 'White') { Write-Host $m -ForegroundColor $c }
function Step($m) { Write-Host ''; Write-Host "==> $m" -ForegroundColor Cyan }
function GB($bytes) { '{0:N2} GB' -f ($bytes / 1GB) }

# ---------- Log ----------
$logDir = Join-Path $BaseDir 'logs'
New-Item -ItemType Directory -Force $logDir | Out-Null
$logFile = Join-Path $logDir ("builder-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
try { Start-Transcript -Path $logFile -Append | Out-Null } catch {}

$mountedImage = $null; $mountedIso = $null; $hivesLoaded = @()
try {
    Say '============================================================' Cyan
    Say ' Tahoe11 Lite Builder v1.0' Cyan
    Say ' ISO Windows 11 ramping + tampilan kaca ala macOS Tahoe' Cyan
    Say '============================================================' Cyan
    Say 'Catatan jujur: ISO 1 GB tidak realistis untuk Windows 11 yang berfungsi'
    Say '(driver, codec kamera/video, Store, Update). Target realistis:'
    Say '  Lite    : sekitar 3,5 - 4,5 GB'
    Say '  Extreme : sekitar 3,0 - 3,8 GB'
    Say 'tergantung ISO sumber & edisi. Kompresi ESD maksimum dipakai.'
    Say "Log: $logFile"

    # ---------- Admin ----------
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
               ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) { throw 'Jalankan sebagai Administrator: klik kanan 1-Buat-ISO-Tahoe11-Lite.bat > Run as administrator.' }

    # ---------- Pilih ISO sumber ----------
    if (-not $IsoPath) {
        try {
            Add-Type -AssemblyName System.Windows.Forms
            $dlg = New-Object System.Windows.Forms.OpenFileDialog
            $dlg.Title = 'Pilih ISO Windows 11 RESMI dari Microsoft'
            $dlg.Filter = 'File ISO (*.iso)|*.iso'
            if ($dlg.ShowDialog() -eq 'OK') { $IsoPath = $dlg.FileName }
        } catch {}
    }
    if (-not $IsoPath) { $IsoPath = Read-Host 'Path ISO Windows 11 resmi (contoh D:\Win11.iso)' }
    $IsoPath = $IsoPath.Trim('"')
    if (-not (Test-Path $IsoPath)) { throw "ISO tidak ditemukan: $IsoPath" }
    $srcSize = (Get-Item $IsoPath).Length
    Say "ISO sumber: $IsoPath ($(GB $srcSize)) - file asli TIDAK akan diubah/dihapus."

    # ---------- Profil ----------
    if (-not $Profile) {
        Say ''
        Say '[1] LITE (disarankan) - hapus bloatware, TETAP ada: Microsoft Store,'
        Say '    Defender, Windows Update, Kamera, codec media, Xbox.'
        Say '[2] EXTREME - lebih ramping, tapi Xbox/OneDrive/Kamera bawaan/Paint/'
        Say '    Snipping/Terminal ikut terhapus dan sebagian fitur bisa rusak.'
        $pick = Read-Host 'Pilih profil [1/2]'
        $Profile = if ($pick -eq '2') { 'Extreme' } else { 'Lite' }
    }
    if ($Profile -eq 'Extreme') {
        Say 'PERINGATAN EXTREME: bisa mematikan Xbox, OneDrive, dan sebagian fitur.' Yellow
        $ok = Read-Host 'Ketik YA untuk lanjut Extreme'
        if ($ok -ne 'YA') { throw 'Dibatalkan pengguna.' }
    }
    $modePick = Read-Host "Tampilan awal: [1] Gelap (disarankan)  [2] Cerah"
    if ($modePick -eq '2') { $Mode = 'Cerah' } elseif ($modePick -eq '1') { $Mode = 'Gelap' }

    # ---------- Folder kerja & ruang disk ----------
    if (-not $WorkDir) { $WorkDir = Join-Path $BaseDir 'work' }
    $isoTree  = Join-Path $WorkDir 'iso'
    $mountDir = Join-Path $WorkDir 'mount'
    $drive = (Get-Item $BaseDir).PSDrive
    $free = (Get-PSDrive $drive.Name).Free
    Say "Ruang kosong di drive $($drive.Name): $(GB $free) (perlu sekitar 25 GB selama proses)."
    if ($free -lt 25GB) { throw 'Ruang disk kurang dari 25 GB. Kosongkan ruang atau pindahkan folder builder ke drive lain.' }
    if (Test-Path $WorkDir) {
        $reuse = Read-Host "Folder kerja lama ada di $WorkDir. Hapus dan mulai bersih? [YA/Enter=berhenti]"
        if ($reuse -ne 'YA') { throw 'Dibatalkan. Hapus/pindahkan folder work lama dulu.' }
        Remove-Item $WorkDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force $isoTree, $mountDir | Out-Null

    # ---------- Salin isi ISO ----------
    Step 'Memasang (mount) ISO sumber dan menyalin isinya...'
    $mountedIso = Mount-DiskImage -ImagePath $IsoPath -PassThru
    $vol = $mountedIso | Get-Volume
    if (-not $vol.DriveLetter) { throw 'ISO terpasang tapi tidak dapat huruf drive. Coba mount manual di Explorer.' }
    $srcRoot = "$($vol.DriveLetter):\"
    & robocopy $srcRoot $isoTree /E /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "Penyalinan ISO gagal (robocopy kode $LASTEXITCODE)." }
    Dismount-DiskImage -ImagePath $IsoPath | Out-Null; $mountedIso = $null
    Say 'Isi ISO tersalin. ISO asli dilepas dan tidak diubah.' Green

    # ---------- Pilih edisi (satu edisi saja = jauh lebih kecil) ----------
    $esd = Join-Path $isoTree 'sources\install.esd'
    $wim = Join-Path $isoTree 'sources\install.wim'
    $srcImg = if (Test-Path $esd) { $esd } elseif (Test-Path $wim) { $wim } else { $null }
    if (-not $srcImg) { throw 'sources\install.esd / install.wim tidak ditemukan. Ini bukan ISO instalasi Windows 11 yang lengkap?' }
    $images = Get-WindowsImage -ImagePath $srcImg
    Step 'Edisi di dalam ISO:'
    foreach ($im in $images) { Say ("  [{0}] {1}  ({2})" -f $im.ImageIndex, $im.ImageName, (GB $im.ImageSize)) }
    if ($EditionIndex -lt 1) {
        $sel = Read-Host 'Pilih nomor edisi (satu saja; Pro/Home sesuai lisensi Anda)'
        $EditionIndex = [int]$sel
    }
    $chosen = $images | Where-Object ImageIndex -eq $EditionIndex
    if (-not $chosen) { throw "Edisi nomor $EditionIndex tidak ada." }
    Say "Edisi dipilih: $($chosen.ImageName). Edisi lain dibuang agar ISO kecil." Green

    Step 'Mengekspor edisi terpilih saja (kompresi maksimum)...'
    $tmpWim = Join-Path $WorkDir 'install-single.wim'
    & dism.exe /Export-Image /SourceImageFile:$srcImg /SourceIndex:$EditionIndex `
        /DestinationImageFile:$tmpWim /Compress:max /CheckIntegrity
    if ($LASTEXITCODE -ne 0) { throw "DISM Export-Image gagal (kode $LASTEXITCODE). Lihat log." }
    Remove-Item $esd, $wim -Force -ErrorAction SilentlyContinue
    Move-Item $tmpWim $wim -Force

    # ---------- Mount image & hapus bloatware offline ----------
    Step 'Memasang image Windows (mount) untuk dibersihkan...'
    Mount-WindowsImage -ImagePath $wim -Index 1 -Path $mountDir | Out-Null
    $mountedImage = $mountDir

    $patterns = @($script:BloatLite)
    if ($Profile -eq 'Extreme') { $patterns += $script:BloatExtremeExtra }
    Step "Menghapus bloatware offline (profil $Profile)..."
    $provisioned = Get-AppxProvisionedPackage -Path $mountDir
    $removedCount = 0
    foreach ($pkg in $provisioned) {
        $hit = $false
        foreach ($pat in $patterns) { if ($pkg.DisplayName -like $pat) { $hit = $true; break } }
        if ($hit) {
            try {
                Remove-AppxProvisionedPackage -Path $mountDir -PackageName $pkg.PackageName | Out-Null
                Say "  [hapus] $($pkg.DisplayName)"; $removedCount++
            } catch { Say "  [lewati] $($pkg.DisplayName): $($_.Exception.Message)" DarkYellow }
        }
    }
    Say "$removedCount paket bloatware terhapus. Paket yang tidak ada otomatis dilewati." Green
    if ($Profile -eq 'Extreme') {
        foreach ($od in 'Windows\SysWOW64\OneDriveSetup.exe', 'Windows\System32\OneDriveSetup.exe') {
            $p = Join-Path $mountDir $od
            if (Test-Path $p) { try { Remove-Item $p -Force; Say "  [hapus] $od" } catch { Say "  [lewati] $od" DarkYellow } }
        }
    }

    # ---------- Suntik aset Tahoe11 ke C:\Tahoe11 ----------
    Step 'Menyuntikkan wallpaper, suara, Dock, Kamera, dan Player ke image...'
    $dest = Join-Path $mountDir 'Tahoe11'
    New-Item -ItemType Directory -Force $dest | Out-Null
    foreach ($sub in 'assets', 'apps', 'scripts') {
        & robocopy (Join-Path $BaseDir $sub) (Join-Path $dest $sub) /E /NFL /NDL /NJH /NJS /NP | Out-Null
    }
    Copy-Item (Join-Path $BaseDir 'Tahoe11-Lite-Panduan.md') $dest -ErrorAction SilentlyContinue
    Say 'Aset masuk ke C:\Tahoe11 pada Windows hasil instalasi.' Green

    # ---------- Registry offline ----------
    Step 'Mengatur registry offline (anti-iklan, tema, suara, OEM)...'
    $hives = @{
        'HKLM\T11SOFT' = (Join-Path $mountDir 'Windows\System32\config\SOFTWARE')
        'HKLM\T11DEF'  = (Join-Path $mountDir 'Users\Default\NTUSER.DAT')
    }
    foreach ($name in $hives.Keys) {
        & reg.exe load $name $hives[$name] | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Gagal memuat hive $name" }
        $hivesLoaded += $name
    }
    function RegSet($key, $name, $value, $type = 'REG_DWORD') {
        & reg.exe add $key /v $name /t $type /d $value /f | Out-Null
    }
    $wallFile = if ($Mode -eq 'Gelap') { 'Tahoe11-Gelap.jpg' } else { 'Tahoe11-Cerah.jpg' }
    $lightVal = if ($Mode -eq 'Cerah') { 1 } else { 0 }
    # Kebijakan mesin: consumer features, Copilot, Widgets, saran pencarian, telemetri dasar
    RegSet 'HKLM\T11SOFT\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsConsumerFeatures' 1
    RegSet 'HKLM\T11SOFT\Policies\Microsoft\Windows\CloudContent' 'DisableSoftLanding' 1
    RegSet 'HKLM\T11SOFT\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1
    RegSet 'HKLM\T11SOFT\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' 0
    RegSet 'HKLM\T11SOFT\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' 1
    RegSet 'HKLM\T11SOFT\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 1
    RegSet 'HKLM\T11SOFT\Microsoft\Windows\CurrentVersion\OEMInformation' 'Manufacturer' 'Tahoe11 Lite' 'REG_SZ'
    RegSet 'HKLM\T11SOFT\Microsoft\Windows\CurrentVersion\OEMInformation' 'Model' 'Tahoe11 Lite' 'REG_SZ'
    RegSet 'HKLM\T11SOFT\Microsoft\Windows\CurrentVersion\PersonalizationCSP' 'LockScreenImagePath' 'C:\Tahoe11\assets\wallpapers\Tahoe11-LayarKunci.jpg' 'REG_SZ'
    RegSet 'HKLM\T11SOFT\Microsoft\Windows\CurrentVersion\PersonalizationCSP' 'LockScreenImageUrl' 'C:\Tahoe11\assets\wallpapers\Tahoe11-LayarKunci.jpg' 'REG_SZ'
    RegSet 'HKLM\T11SOFT\Microsoft\Windows\CurrentVersion\PersonalizationCSP' 'LockScreenImageStatus' 1
    # Profil pengguna bawaan: wallpaper, mode warna, transparansi, animasi, taskbar tengah
    RegSet 'HKLM\T11DEF\Control Panel\Desktop' 'Wallpaper' "C:\Tahoe11\assets\wallpapers\$wallFile" 'REG_SZ'
    RegSet 'HKLM\T11DEF\Control Panel\Desktop' 'WallpaperStyle' '10' 'REG_SZ'
    RegSet 'HKLM\T11DEF\Control Panel\Desktop' 'MenuShowDelay' '80' 'REG_SZ'
    RegSet 'HKLM\T11DEF\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '1' 'REG_SZ'
    $pers = 'HKLM\T11DEF\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    RegSet $pers 'AppsUseLightTheme' $lightVal
    RegSet $pers 'SystemUsesLightTheme' $lightVal
    RegSet $pers 'EnableTransparency' 1
    $adv = 'HKLM\T11DEF\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    RegSet $adv 'TaskbarAl' 1; RegSet $adv 'TaskbarDa' 0; RegSet $adv 'TaskbarMn' 0
    RegSet $adv 'TaskbarAnimations' 1; RegSet $adv 'ListviewAlphaSelect' 1
    $cdm = 'HKLM\T11DEF\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
    foreach ($n in 'SubscribedContent-338387Enabled','SubscribedContent-338388Enabled',
                   'SubscribedContent-338389Enabled','SubscribedContent-338393Enabled',
                   'SubscribedContent-353694Enabled','SubscribedContent-353696Enabled',
                   'SilentInstalledAppsEnabled','ContentDeliveryAllowed','OemPreInstalledAppsEnabled',
                   'PreInstalledAppsEnabled','SoftLandingEnabled','RotatingLockScreenEnabled') {
        RegSet $cdm $n 0
    }
    RegSet 'HKLM\T11DEF\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1
    # Suara untuk pengguna baru
    $soundMap = @{
        'WindowsLogon' = 'Tahoe11-Startup.wav'; 'SystemNotification' = 'Tahoe11-Notifikasi.wav'
        'Notification.Default' = 'Tahoe11-Notifikasi.wav'; 'SystemAsterisk' = 'Tahoe11-Notifikasi.wav'
        'SystemExclamation' = 'Tahoe11-Error.wav'; 'SystemHand' = 'Tahoe11-Error.wav'
        'EmptyRecycleBin' = 'Tahoe11-Sampah.wav'; 'MenuCommand' = 'Tahoe11-Klik.wav'
    }
    foreach ($ev in $soundMap.Keys) {
        & reg.exe add "HKLM\T11DEF\AppEvents\Schemes\Apps\.Default\$ev\.Current" /ve /t REG_SZ `
            /d "C:\Tahoe11\assets\sounds\$($soundMap[$ev])" /f | Out-Null
    }
    [gc]::Collect(); [gc]::WaitForPendingFinalizers()
    foreach ($name in $hivesLoaded) { & reg.exe unload $name | Out-Null }
    $hivesLoaded = @()
    Say 'Registry selesai.' Green

    Step 'Menyimpan image (unmount + commit). Ini bisa beberapa menit...'
    Dismount-WindowsImage -Path $mountDir -Save | Out-Null
    $mountedImage = $null

    # ---------- Kompresi ESD recovery (paling kecil) ----------
    Step 'Mengompres ke install.esd (recovery, paling kecil)...'
    $esdOut = Join-Path $isoTree 'sources\install.esd'
    & dism.exe /Export-Image /SourceImageFile:$wim /SourceIndex:1 `
        /DestinationImageFile:$esdOut /Compress:recovery /CheckIntegrity
    if ($LASTEXITCODE -ne 0) { throw "DISM Export ESD gagal (kode $LASTEXITCODE). Lihat log." }
    Remove-Item $wim -Force

    # ---------- autounattend + SetupComplete ----------
    $ua = Get-Content (Join-Path $BaseDir 'autounattend.xml') -Raw
    $ua = $ua -replace '__TAHOE_MODE__', $Mode
    Set-Content (Join-Path $isoTree 'autounattend.xml') $ua -Encoding UTF8
    $setupScripts = Join-Path $isoTree 'sources\$OEM$\$$\Setup\Scripts'
    New-Item -ItemType Directory -Force $setupScripts | Out-Null
    @'
@echo off
rem Tahoe11 Lite - layar kunci + suara startup (jalan sebagai SYSTEM sebelum login pertama)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImagePath /t REG_SZ /d "C:\Tahoe11\assets\wallpapers\Tahoe11-LayarKunci.jpg" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImageUrl /t REG_SZ /d "C:\Tahoe11\assets\wallpapers\Tahoe11-LayarKunci.jpg" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP" /v LockScreenImageStatus /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation" /v DisableStartupSound /t REG_DWORD /d 0 /f
exit /b 0
'@ | Set-Content (Join-Path $setupScripts 'SetupComplete.cmd') -Encoding ASCII
    Say 'autounattend.xml (id-ID, SE Asia, tanpa product key/kata sandi bawaan) terpasang.' Green

    # ---------- Buat ISO dengan oscdimg ----------
    if (-not $OutputIso) {
        $OutputIso = Join-Path $BaseDir ("Tahoe11-Lite-{0}-{1}.iso" -f $Profile, (Get-Date -Format 'yyyyMMdd'))
    }
    $oscdimg = @(
        (Join-Path $BaseDir 'tools\oscdimg.exe'),
        "${env:ProgramFiles(x86)}\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe",
        "$env:ProgramFiles\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $oscdimg) {
        $cmd = Get-Command oscdimg.exe -ErrorAction SilentlyContinue
        if ($cmd) { $oscdimg = $cmd.Source }
    }
    if (-not $oscdimg) {
        Say ''
        Say 'oscdimg.exe TIDAK ditemukan, jadi ISO belum bisa dibungkus.' Yellow
        Say 'Folder ISO yang sudah jadi tetap aman di:' Yellow
        Say "  $isoTree" Yellow
        Say 'Cara menyelesaikan (gratis, sekali saja):'
        Say '  1. Unduh Windows ADK dari Microsoft, pasang hanya "Deployment Tools".'
        Say '  2. ATAU salin oscdimg.exe ke folder tools\ di paket ini.'
        Say '  3. Jalankan builder lagi (folder work akan dibuat ulang), atau bungkus manual:'
        Say '     oscdimg -m -o -u2 -udfver102 -bootdata:2#p0,e,b"<folder>\boot\etfsboot.com"#pEF,e,b"<folder>\efi\microsoft\boot\efisys.bin" -lTAHOE11_LITE "<folder>" "<output.iso>"'
        Say 'Lihat tools\BACA-oscdimg.txt untuk detail.'
        Read-Host 'Tekan Enter untuk menutup'
        return
    }
    Step "Membungkus ISO bootable dengan oscdimg..."
    $bootData = '2#p0,e,b"{0}"#pEF,e,b"{1}"' -f (Join-Path $isoTree 'boot\etfsboot.com'),
                                                  (Join-Path $isoTree 'efi\microsoft\boot\efisys.bin')
    & $oscdimg -m -o -u2 -udfver102 "-bootdata:$bootData" -lTAHOE11_LITE $isoTree $OutputIso
    if ($LASTEXITCODE -ne 0) { throw "oscdimg gagal (kode $LASTEXITCODE). Folder siap tetap ada di $isoTree" }

    $outSize = (Get-Item $OutputIso).Length
    Say ''
    Say '============================================================' Green
    Say ' SELESAI!' Green
    Say " ISO sumber : $(GB $srcSize)" Green
    Say " ISO Tahoe11: $(GB $outSize)  ->  $OutputIso" Green
    Say " Profil     : $Profile | Edisi: $($chosen.ImageName) | Tampilan: $Mode" Green
    Say '============================================================' Green
    Say 'Langkah berikut: buat USB bootable (Rufus/Ventoy), backup data, lalu install.'
    Say 'Aktivasi memakai lisensi Windows Anda sendiri (tidak ada bypass di sini).'
    $clean = Read-Host 'Hapus folder kerja sementara (work) untuk menghemat disk? [YA/Enter=simpan]'
    if ($clean -eq 'YA') { Remove-Item $WorkDir -Recurse -Force; Say 'Folder work dihapus.' }
}
catch {
    Say ''
    Say "GAGAL: $($_.Exception.Message)" Red
    Say "Detail ada di log: $logFile" Yellow
    Say 'ISO asli Anda tidak diubah/dihapus.' Yellow
}
finally {
    foreach ($name in $hivesLoaded) { & reg.exe unload $name 2>$null | Out-Null }
    if ($mountedImage) {
        Say 'Membersihkan mount image yang tertinggal (discard)...' Yellow
        try { Dismount-WindowsImage -Path $mountedImage -Discard | Out-Null } catch {
            Say 'Mount masih terkunci. Jalankan sebagai Admin: dism /Cleanup-Mountpoints lalu hapus folder work.' Yellow
        }
    }
    if ($mountedIso) { try { Dismount-DiskImage -ImagePath $IsoPath | Out-Null } catch {} }
    try { Stop-Transcript | Out-Null } catch {}
}
Read-Host 'Tekan Enter untuk menutup'
