$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    $psExe = (Get-Process -Id $PID).Path

    if ($PSCommandPath) {
        Start-Process -FilePath $psExe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    }
    else {
        $remoteUrl = "https://raw.githubusercontent.com/khan-debug/Office-professional-Plus_2021/main/install.ps1"
        Start-Process -FilePath $psExe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"irm '$remoteUrl' | iex`""
    }
    exit
}

$dest = "C:\OfficeInstall"
$zip = "$env:TEMP\OfficeRepo.zip"
$extracted = "$env:TEMP\OfficeExtracted"

New-Item -ItemType Directory -Path $dest, $extracted -Force | Out-Null
Invoke-WebRequest -Uri "https://github.com/khan-debug/Office-professional-Plus_2021/archive/refs/heads/main.zip" -OutFile $zip
Expand-Archive -Path $zip -DestinationPath $extracted -Force

Copy-Item -Path "$extracted\Office-professional-Plus_2021-main\*" -Destination $dest -Recurse -Force

Set-Location -Path $dest
Start-Process -FilePath "$dest\setup.exe" -ArgumentList "/configure `"$dest\Configuration.xml`"" -Wait

Set-Location -Path $env:SystemRoot
Remove-Item -Path $dest, $zip, $extracted -Recurse -Force -ErrorAction SilentlyContinue

irm https://get.activated.win | iex
