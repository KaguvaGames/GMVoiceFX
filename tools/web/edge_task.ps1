# Starts Edge without a window in the logged-in desktop session, where it can use the graphics card (over SSH alone it can't), and
# stops it again after -Seconds or when the file <Profile>.stop appears. For run_web.sh with GPU=1.
param([Parameter(Mandatory)][int]$Port, [Parameter(Mandatory)][string]$Folder, [int]$Seconds = 600)
$name = "gmx_gmvoicefx_edge_$Port"; $cmd = "$Folder.cmd"; $stop = "$Folder.stop"
Remove-Item $stop -ErrorAction SilentlyContinue
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
Set-Content -Path $cmd -Encoding ascii -Value "@start `"`" `"$edge`" --headless=new --remote-debugging-port=$Port --user-data-dir=$Folder --no-first-run --mute-audio --window-size=1280,720 about:blank"
schtasks /Create /TN $name /TR "`"$cmd`"" /SC ONCE /ST 00:00 /RU $env:USERNAME /IT /F | Out-Null
schtasks /Run /TN $name | Out-Null
$t0 = Get-Date
while (-not (Test-Path $stop) -and ((Get-Date) - $t0).TotalSeconds -lt $Seconds) { Start-Sleep 1 }
schtasks /Delete /TN $name /F | Out-Null
Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like "*$Folder*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Sleep 1
Remove-Item -Recurse -Force $Folder, $cmd, $stop -ErrorAction SilentlyContinue
