$dest = "C:\OfficeInstall"
$zip = "$env:TEMP\OfficeRepo.zip"
$extracted = "$env:TEMP\OfficeExtracted"

New-Item -ItemType Directory -Path $dest, $extracted -Force | Out-Null
Invoke-WebRequest -Uri "https://github.com/khan-debug/Office-professional-Plus_2021/archive/refs/heads/main.zip" -OutFile $zip
Expand-Archive -Path $zip -DestinationPath $extracted -Force

Copy-Item -Path "$extracted\Office-professional-Plus_2021-main\*" -Destination $dest -Recurse -Force

Set-Location -Path $dest
Start-Process -FilePath "$dest\setup.exe" -ArgumentList "/configure `"$dest\Configuration.xml`"" -Wait
