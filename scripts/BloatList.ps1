# Daftar pola paket Appx bloatware. Dipakai builder ISO (offline) & mode tanpa-install.
# Profil LITE: aman - Microsoft Store, Defender, Windows Update, Kamera, codec media TETAP ada.
$script:BloatLite = @(
    '*Copilot*', '*MicrosoftTeams*', '*Teams*Chat*', 'MicrosoftTeams',
    '*Clipchamp*', '*MicrosoftSolitaireCollection*', '*CasualGames*', '*BubbleWitch*',
    '*CandyCrush*', '*Disney*', '*SpotifyMusic*', '*TikTok*', '*Facebook*', '*Twitter*',
    '*BingNews*', '*BingWeather*', '*WebExperience*', '*Widgets*',
    '*OfficeHub*', '*MicrosoftOfficeHub*', '*GetHelp*', '*Getstarted*', '*People*',
    '*WindowsMaps*', '*ZuneVideo*', '*Movies*TV*', '*YourPhone*', '*CrossDevice*',
    '*QuickAssist*', '*Family*', '*Todos*', '*PowerAutomateDesktop*',
    '*OutlookForWindows*', '*DevHome*', '*MicrosoftJournal*', '*Whiteboard*',
    '*BingSearch*', '*StartExperiencesApp*'
)
# Profil EXTREME: tambahan di bawah ini. PERINGATAN: bisa mematikan Xbox, sebagian
# fitur Store/game, dan OneDrive. Gunakan hanya jika paham risikonya.
$script:BloatExtremeExtra = @(
    '*Xbox*', '*GamingServices*', '*OneDrive*', '*SkypeApp*', '*WindowsFeedbackHub*',
    '*WindowsAlarms*', '*WindowsSoundRecorder*', '*WindowsCamera*',
    '*StickyNotes*', '*Paint*', '*ScreenSketch*', '*SnippingTool*', '*WindowsTerminal*'
)
# Catatan: WindowsCamera hanya di Extreme karena Tahoe Kamera menggantikannya;
# profil Lite mempertahankannya. Paint/Snipping/Terminal juga hanya Extreme.
