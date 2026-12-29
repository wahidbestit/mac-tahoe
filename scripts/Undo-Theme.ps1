# Tahoe11 - kembalikan tampilan ke bawaan Windows sejauh bisa.
# Aplikasi bloatware yang sudah terhapus TIDAK otomatis kembali:
# pasang lagi dari Microsoft Store, atau pakai Restore Point "Sebelum Tahoe11 Lite".
$ErrorActionPreference = 'Continue'
Write-Host 'Mengembalikan tampilan bawaan Windows...' -ForegroundColor Cyan

$defWall = Join-Path $env:SystemRoot 'Web\Wallpaper\Windows\img0.jpg'
if (Test-Path $defWall) {
    Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name Wallpaper -Value $defWall
    Add-Type -Namespace Tahoe11Undo -Name Native -MemberDefinition `
        '[DllImport("user32.dll", CharSet=CharSet.Auto)] public static extern int SystemParametersInfo(int a,int b,string c,int d);' `
        -ErrorAction SilentlyContinue
    try { [Tahoe11Undo.Native]::SystemParametersInfo(20, 0, $defWall, 3) | Out-Null } catch {}
}
$pers = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
Set-ItemProperty $pers -Name AppsUseLightTheme   -Value 1 -Type DWord
Set-ItemProperty $pers -Name SystemUsesLightTheme -Value 1 -Type DWord
Set-ItemProperty $pers -Name EnableTransparency   -Value 1 -Type DWord
$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty $adv -Name TaskbarDa -Value 1 -Type DWord
Set-ItemProperty $adv -Name TaskbarMn -Value 1 -Type DWord
# TaskbarAl=1 (tengah) adalah bawaan Windows 11, dibiarkan.

# Suara: hapus skema kustom Tahoe11 (kembali ke bawaan)
foreach ($ev in 'WindowsLogon','SystemNotification','Notification.Default','SystemAsterisk',
                'SystemExclamation','SystemHand','EmptyRecycleBin','MenuCommand') {
    $p = "HKCU:\AppEvents\Schemes\Apps\.Default\$ev\.Current"
    if (Test-Path $p) { Remove-ItemProperty $p -Name '(default)' -ErrorAction SilentlyContinue }
}
# Saran/iklan & Copilot: hapus kebijakan pemblokir Tahoe11
$content = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
foreach ($n in 'SubscribedContent-338387Enabled','SubscribedContent-338388Enabled',
               'SubscribedContent-338389Enabled','SubscribedContent-338393Enabled',
               'SubscribedContent-353694Enabled','SubscribedContent-353696Enabled',
               'SilentInstalledAppsEnabled','ContentDeliveryAllowed','OemPreInstalledAppsEnabled',
               'PreInstalledAppsEnabled','SoftLandingEnabled','RotatingLockScreenEnabled') {
    Remove-ItemProperty $content -Name $n -ErrorAction SilentlyContinue
}
Remove-ItemProperty 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' `
    -Name TurnOffWindowsCopilot -ErrorAction SilentlyContinue
# Layar kunci kustom (butuh admin; abaikan bila gagal)
try { Remove-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP' `
        -Name LockScreenImagePath, LockScreenImageUrl, LockScreenImageStatus -ErrorAction Stop } catch {}

# Shortcut + autostart Dock
foreach ($dir in @([Environment]::GetFolderPath('Desktop'),
                   (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'))) {
    foreach ($n in 'Tahoe11 Dock','Tahoe Kamera','Tahoe Player') {
        Remove-Item (Join-Path $dir "$n.lnk") -Force -ErrorAction SilentlyContinue
    }
}
Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' `
    -Name 'Tahoe11Dock' -ErrorAction SilentlyContinue

Write-Host ''
Write-Host 'Tampilan dikembalikan. Keluar-masuk (sign out/in) agar semua berubah.' -ForegroundColor Green
Write-Host 'Dock yang sedang berjalan: klik kanan dock > Tutup Dock.'
Write-Host 'Aplikasi yang terhapus saat debloat: pasang lagi dari Microsoft Store,'
Write-Host 'atau pulihkan Restore Point "Sebelum Tahoe11 Lite" (cari "Create a restore point").'
Read-Host 'Tekan Enter untuk menutup'
