# Tahoe11 - mode TANPA install ulang: terapkan tema + (opsional) debloat di Windows sekarang.
$BaseDir = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'BloatList.ps1')
$ErrorActionPreference = 'Continue'

Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' Tahoe11 Lite - Terapkan di Windows Sekarang (tanpa reinstall)' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host 'Membuat titik pemulihan (restore point) dulu...'
try {
    Enable-ComputerRestore -Drive $env:SystemDrive -ErrorAction SilentlyContinue
    Checkpoint-Computer -Description 'Sebelum Tahoe11 Lite' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
    Write-Host 'Restore point dibuat.' -ForegroundColor Green
} catch { Write-Host "Restore point gagal dibuat ($($_.Exception.Message)). Lanjut tetap bisa; pertimbangkan backup manual." -ForegroundColor Yellow }

$mode = Read-Host 'Pilih tampilan: [1] Gelap (disarankan)  [2] Cerah'
$modeName = if ($mode -eq '2') { 'Cerah' } else { 'Gelap' }
& (Join-Path $PSScriptRoot 'Apply-Theme.ps1') -BaseDir $BaseDir -Mode $modeName

Write-Host ''
Write-Host 'Hapus bloatware untuk pengguna ini? (Copilot, Teams Chat, Clipchamp, game bawaan,' -ForegroundColor Yellow
Write-Host 'News/Weather/Widgets, Office Hub, aplikasi sponsor, dll.)' -ForegroundColor Yellow
Write-Host 'Microsoft Store, Defender, Windows Update, dan Kamera TIDAK dihapus.' -ForegroundColor Yellow
Write-Host 'Catatan: aplikasi yang terhapus bisa dipasang lagi dari Microsoft Store.' -ForegroundColor Yellow
$ans = Read-Host 'Ketik YA untuk menghapus, atau Enter untuk melewati'
if ($ans -eq 'YA') {
    $removed = 0
    foreach ($pat in $script:BloatLite) {
        Get-AppxPackage -Name $pat -ErrorAction SilentlyContinue | ForEach-Object {
            Write-Host "  Menghapus $($_.Name)..."
            try { Remove-AppxPackage -Package $_.PackageFullName -ErrorAction Stop; $removed++ }
            catch { Write-Host "    dilewati: $($_.Exception.Message)" -ForegroundColor DarkYellow }
        }
    }
    Write-Host "Debloat selesai. $removed paket terhapus." -ForegroundColor Green
} else {
    Write-Host 'Debloat dilewati. Tema tetap diterapkan.'
}

Write-Host ''
$startDock = Read-Host 'Nyalakan Tahoe11 Dock sekarang? [Enter = ya, ketik N = tidak]'
if ($startDock -ne 'N') {
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSScriptRoot\Dock.ps1`" -BaseDir `"$BaseDir`""
    Write-Host 'Dock dinyalakan di bawah layar. Klik kanan dock untuk autostart / menutup.'
}
Write-Host ''
Write-Host 'Selesai! Untuk mengembalikan tampilan: jalankan 3-Kembalikan-Tampilan.bat' -ForegroundColor Green
Read-Host 'Tekan Enter untuk menutup'
