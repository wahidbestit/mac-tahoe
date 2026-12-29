# Tahoe11 Dock - dock kaca gaya macOS (orisinil), WPF bawaan Windows. Tanpa unduhan.
param([string]$BaseDir = (Split-Path $PSScriptRoot -Parent))
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Drawing

$edge = @("$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
          "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1

function Open-AppFile([string]$html) {
    $p = Join-Path $BaseDir "apps\$html"
    if ($edge) { Start-Process $edge -ArgumentList "--app=`"file:///$($p -replace '\\','/')`"" }
    else { Start-Process $p }
}

$items = @(
    @{ Name = 'Finder (File Explorer)'; Glyph = '🙂'; Color = '#38BDF8'; Action = { Start-Process explorer.exe } },
    @{ Name = 'Browser';                Glyph = '🌐'; Color = '#60A5FA'; Action = { if ($edge) { Start-Process $edge } else { Start-Process 'https://www.bing.com' } } },
    @{ Name = 'Tahoe Kamera';           Glyph = '📷'; Color = '#14B8A6'; Action = { Open-AppFile 'TahoeCamera.html' } },
    @{ Name = 'Tahoe Player';           Glyph = '▶';  Color = '#8B5CF6'; Action = { Open-AppFile 'TahoePlayer.html' } },
    @{ Name = 'Musik';                  Glyph = '🎵'; Color = '#EC4899'; Action = { Start-Process 'ms-settings:sound' } },
    @{ Name = 'Pengaturan';             Glyph = '⚙';  Color = '#64748B'; Action = { Start-Process 'ms-settings:' } },
    @{ Name = 'Recycle Bin';            Glyph = '🗑'; Color = '#94A3B8'; Action = { Start-Process explorer.exe -ArgumentList 'shell:RecycleBinFolder' } }
)

$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ShowInTaskbar="False" Topmost="True" ResizeMode="NoResize"
        Width="640" Height="110" Title="Tahoe11 Dock">
  <Border CornerRadius="28" Background="#59FFFFFF" BorderBrush="#80FFFFFF" BorderThickness="1" Margin="6" Padding="14,10">
    <StackPanel x:Name="Bar" Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Center"/>
  </Border>
</Window>
'@
$win = [Windows.Markup.XamlReader]::Parse($xaml)
$bar = $win.FindName('Bar')

foreach ($it in $items) {
    $btn = New-Object Windows.Controls.Button
    $btn.Width = 64; $btn.Height = 64; $btn.Margin = '5,0'
    $btn.ToolTip = $it.Name; $btn.Cursor = 'Hand'
    $btn.Background = [Windows.Media.BrushConverter]::new().ConvertFromString($it.Color)
    $btn.BorderThickness = 0
    $tpl = [Windows.Markup.XamlReader]::Parse(
        '<ControlTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" TargetType="Button">' +
        '<Border CornerRadius="16" Background="{TemplateBinding Background}">' +
        '<ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border></ControlTemplate>')
    $btn.Template = $tpl
    $txt = New-Object Windows.Controls.TextBlock
    $txt.Text = $it.Glyph; $txt.FontSize = 30; $txt.Foreground = [Windows.Media.Brushes]::White
    $btn.Content = $txt
    $act = $it.Action
    $btn.Add_Click({ & $act }.GetNewClosure())
    # Animasi membesar saat hover (magnifikasi ala dock)
    $scale = New-Object Windows.Media.ScaleTransform(1, 1)
    $btn.RenderTransform = $scale
    $btn.RenderTransformOrigin = New-Object Windows.Point(0.5, 1)
    $btn.Add_MouseEnter({
        $a = New-Object Windows.Media.Animation.DoubleAnimation(1.28, [TimeSpan]::FromMilliseconds(160))
        $scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $a)
        $scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $a)
    }.GetNewClosure())
    $btn.Add_MouseLeave({
        $a = New-Object Windows.Media.Animation.DoubleAnimation(1.0, [TimeSpan]::FromMilliseconds(160))
        $scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $a)
        $scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $a)
    }.GetNewClosure())
    [void]$bar.Children.Add($btn)
}

# Menu klik kanan: tutup dock / autostart
$menu = New-Object Windows.Controls.ContextMenu
$miAuto = New-Object Windows.Controls.MenuItem; $miAuto.Header = 'Jalankan otomatis saat login (nyala/mati)'
$miAuto.Add_Click({
    $runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    $cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`" -BaseDir `"$BaseDir`""
    if (Get-ItemProperty -Path $runKey -Name 'Tahoe11Dock' -ErrorAction SilentlyContinue) {
        Remove-ItemProperty -Path $runKey -Name 'Tahoe11Dock' -ErrorAction SilentlyContinue
        [Windows.MessageBox]::Show('Autostart Dock dimatikan.', 'Tahoe11 Dock') | Out-Null
    } else {
        Set-ItemProperty -Path $runKey -Name 'Tahoe11Dock' -Value $cmd
        [Windows.MessageBox]::Show('Autostart Dock dinyalakan. Dock muncul otomatis setiap login.', 'Tahoe11 Dock') | Out-Null
    }
})
$miClose = New-Object Windows.Controls.MenuItem; $miClose.Header = 'Tutup Dock'
$miClose.Add_Click({ $win.Close() })
[void]$menu.Items.Add($miAuto); [void]$menu.Items.Add($miClose)
$win.ContextMenu = $menu

$win.Add_Loaded({
    $area = [Windows.SystemParameters]::WorkArea
    $win.Left = $area.Left + ($area.Width - $win.Width) / 2
    $win.Top  = $area.Bottom - $win.Height - 4
})
[void]$win.ShowDialog()
