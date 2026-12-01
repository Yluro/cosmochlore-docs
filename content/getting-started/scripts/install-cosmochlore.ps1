$dir = "$env:LOCALAPPDATA\Programs\cosmochlore"
New-Item -ItemType Directory -Force $dir | Out-Null
$tmp = Join-Path $env:TEMP "cosmochlore-install"
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $tmp | Out-Null
Invoke-WebRequest https://github.com/Yluro/cosmochlore/releases/latest/download/cosmochlore-x86_64-pc-windows-msvc.zip -OutFile "$tmp\cosmochlore.zip"
Expand-Archive "$tmp\cosmochlore.zip" -DestinationPath $tmp
Copy-Item "$tmp\cosmochlore.exe" $dir -Force   # replaces an older install, if any
Remove-Item $tmp -Recurse -Force

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$entries = $userPath -split ";" | Where-Object { $_ }
if ($entries -notcontains $dir) {
    [Environment]::SetEnvironmentVariable("Path", (($entries + $dir) -join ";"), "User")
}
