#Requires -Version 5.1
# Office installer with version + app selection (Office Deployment Tool wrapper)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'

$Repo     = 'khan-debug/Office-professional-Plus_2021'
$Branch   = 'main'
$Language = 'en-us'


# ---------------------------------------------------------------
# 1. Self-elevate (works from file or from: irm <url> | iex)
# ---------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    $psExe = (Get-Process -Id $PID).Path

    if ($PSCommandPath) {
        Start-Process -FilePath $psExe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    }
    else {
        $remoteUrl = "https://raw.githubusercontent.com/$Repo/$Branch/install.ps1"
        Start-Process -FilePath $psExe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"irm '$remoteUrl' | iex`""
    }
    exit
}

# ---------------------------------------------------------------
# 2. Catalog
# ---------------------------------------------------------------
$Versions = @(
    @{ Name = 'Office 2019 Pro Plus';                 Channel = 'PerpetualVL2019'; Suite = 'ProPlus2019Volume'; Project = 'ProjectPro2019Volume'; Visio = 'VisioPro2019Volume'; Retail = $false }
    @{ Name = 'Office 2021 Pro Plus';                 Channel = 'PerpetualVL2021'; Suite = 'ProPlus2021Volume'; Project = 'ProjectPro2021Volume'; Visio = 'VisioPro2021Volume'; Retail = $false }
    @{ Name = 'Office 2024 Pro Plus (LTSC)';          Channel = 'PerpetualVL2024'; Suite = 'ProPlus2024Volume'; Project = 'ProjectPro2024Volume'; Visio = 'VisioPro2024Volume'; Retail = $false }
    @{ Name = 'Microsoft 365 Apps (latest, sign-in)'; Channel = 'Current';         Suite = 'O365ProPlusRetail';  Project = 'ProjectProRetail';      Visio = 'VisioProRetail';      Retail = $true  }
)

$Apps = @(
    @{ Id = 'Word';       Name = 'Word' }
    @{ Id = 'Excel';      Name = 'Excel' }
    @{ Id = 'PowerPoint'; Name = 'PowerPoint' }
    @{ Id = 'Outlook';    Name = 'Outlook' }
    @{ Id = 'OneNote';    Name = 'OneNote' }
    @{ Id = 'Access';     Name = 'Access' }
    @{ Id = 'Publisher';  Name = 'Publisher (2019/2021 only)' }
    @{ Id = 'Lync';       Name = 'Skype for Business' }
    @{ Id = 'OneDrive';   Name = 'OneDrive' }
    @{ Id = 'Teams';      Name = 'Teams' }
)

# ---------------------------------------------------------------
# 3. Prompt helpers
# ---------------------------------------------------------------
function Read-Number([string]$Prompt, [int]$Max, [int]$Default = 0) {
    while ($true) {
        $r = (Read-Host $Prompt).Trim()
        if ($Default -and $r -eq '') { return $Default }
        if ($r -match '^\d+$' -and [int]$r -ge 1 -and [int]$r -le $Max) { return [int]$r }
        Write-Host '  Invalid choice.' -ForegroundColor Yellow
    }
}

function Read-YesNo([string]$Prompt, [bool]$Default = $false) {
    $hint = if ($Default) { 'Y/n' } else { 'y/N' }
    $r = (Read-Host "$Prompt [$hint]").Trim()
    if ($r -eq '') { return $Default }
    return ($r -match '^[yY]')
}

function Read-AppSelection([object[]]$Apps) {
    while ($true) {
        $raw = (Read-Host 'Apps (numbers like 1,2,4 | Enter = all | 0 = none)').Trim()
        if ($raw -eq '')  { return @(0..($Apps.Count - 1)) }
        if ($raw -eq '0') { return @() }
        $nums = @($raw -split '[,\s]+' | Where-Object { $_ })
        $bad  = $nums | Where-Object { $_ -notmatch '^\d+$' -or [int]$_ -lt 1 -or [int]$_ -gt $Apps.Count }
        if ($nums.Count -and -not $bad) {
            return @($nums | ForEach-Object { [int]$_ - 1 } | Sort-Object -Unique)
        }
        Write-Host '  Invalid selection.' -ForegroundColor Yellow
    }
}

function Add-ProductXml($Lines, [string]$Id, [string]$Key, [string[]]$Exclude) {
    $keyAttr = ''
    if ($Key) { $keyAttr = " PIDKEY=`"$([Security.SecurityElement]::Escape($Key))`"" }
    $Lines.Add("    <Product ID=`"$Id`"$keyAttr>")
    $Lines.Add("      <Language ID=`"$Language`" />")
    foreach ($e in $Exclude) { $Lines.Add("      <ExcludeApp ID=`"$e`" />") }
    $Lines.Add('    </Product>')
}

# ---------------------------------------------------------------
# 4. Ask the user
# ---------------------------------------------------------------
Clear-Host
Write-Host '== Office version ==' -ForegroundColor Cyan
for ($i = 0; $i -lt $Versions.Count; $i++) {
    Write-Host ("  {0}. {1}" -f ($i + 1), $Versions[$i].Name)
}
$ver = $Versions[(Read-Number 'Choose version (Enter = 2)' $Versions.Count 2) - 1]

Write-Host "`n== Apps ==" -ForegroundColor Cyan
for ($i = 0; $i -lt $Apps.Count; $i++) {
    Write-Host ("  {0,2}. {1}" -f ($i + 1), $Apps[$i].Name)
}
$sel = @(Read-AppSelection $Apps)

Write-Host "`n== Extras ==" -ForegroundColor Cyan
$wantProject = Read-YesNo 'Install Project Pro?'
$wantVisio   = Read-YesNo 'Install Visio Pro?'

if ($sel.Count -eq 0 -and -not $wantProject -and -not $wantVisio) {
    Write-Host 'Nothing selected. Exiting.' -ForegroundColor Yellow
    Read-Host 'Press Enter to close'
    exit
}

# Optional product keys (perpetual versions only). Nothing is embedded in this script.
$keySuite = ''; $keyProject = ''; $keyVisio = ''
if (-not $ver.Retail) {
    Write-Host "`n== Product keys (Enter = skip, activate later) ==" -ForegroundColor Cyan
    if ($sel.Count -gt 0) { $keySuite   = (Read-Host 'Office key').Trim() }
    if ($wantProject)     { $keyProject = (Read-Host 'Project key').Trim() }
    if ($wantVisio)       { $keyVisio   = (Read-Host 'Visio key').Trim() }
}

# ---------------------------------------------------------------
# 5. Build Configuration.xml
# ---------------------------------------------------------------
$arch = if ([Environment]::Is64BitOperatingSystem) { '64' } else { '32' }

$exclude = @()
for ($i = 0; $i -lt $Apps.Count; $i++) {
    if ($sel -notcontains $i) { $exclude += $Apps[$i].Id }
}
if ($exclude -contains 'OneDrive') { $exclude += 'Groove' }

$xml = [System.Collections.Generic.List[string]]::new()
$xml.Add('<Configuration>')
$xml.Add("  <Add OfficeClientEdition=`"$arch`" Channel=`"$($ver.Channel)`">")
if ($sel.Count -gt 0) { Add-ProductXml $xml $ver.Suite   $keySuite   $exclude }
if ($wantProject)     { Add-ProductXml $xml $ver.Project $keyProject @() }
if ($wantVisio)       { Add-ProductXml $xml $ver.Visio   $keyVisio   @() }
$xml.Add('  </Add>')
$xml.Add('  <Property Name="FORCEAPPSHUTDOWN" Value="FALSE" />')
if ($keySuite -or $keyProject -or $keyVisio) {
    $xml.Add('  <Property Name="AUTOACTIVATE" Value="1" />')
}
$xml.Add('  <Updates Enabled="TRUE" />')
$xml.Add('  <RemoveMSI />')
$xml.Add('  <AppSettings>')
$xml.Add('    <User Key="software\microsoft\office\16.0\excel\options" Name="defaultformat" Value="51" Type="REG_DWORD" App="excel16" Id="L_SaveExcelfilesas" />')
$xml.Add('    <User Key="software\microsoft\office\16.0\powerpoint\options" Name="defaultformat" Value="27" Type="REG_DWORD" App="ppt16" Id="L_SavePowerPointfilesas" />')
$xml.Add('    <User Key="software\microsoft\office\16.0\word\options" Name="defaultformat" Value="" Type="REG_SZ" App="word16" Id="L_SaveWordfilesas" />')
$xml.Add('  </AppSettings>')
$xml.Add('</Configuration>')

# ---------------------------------------------------------------
# 6. Summary + confirm
# ---------------------------------------------------------------
$picked = ($sel | ForEach-Object { $Apps[$_].Name -replace ' \(.*\)$', '' }) -join ', '
Write-Host "`n== Summary ==" -ForegroundColor Cyan
Write-Host "  Version : $($ver.Name) ($arch-bit, $Language)"
Write-Host "  Apps    : $(if ($picked) { $picked } else { '(none)' })"
if ($wantProject) { Write-Host '  Extra   : Project Pro' }
if ($wantVisio)   { Write-Host '  Extra   : Visio Pro' }
if ($ver.Retail)  { Write-Host '  Note    : Microsoft 365 needs a subscription sign-in after install.' -ForegroundColor Yellow }

if (-not (Read-YesNo "`nProceed with install?" $true)) {
    Write-Host 'Cancelled.'
    Read-Host 'Press Enter to close'
    exit
}

# ---------------------------------------------------------------
# 7. Download repo, run setup.exe, clean up
# ---------------------------------------------------------------
$dest      = 'C:\OfficeInstall'
$zip       = "$env:TEMP\OfficeRepo.zip"
$extracted = "$env:TEMP\OfficeExtracted"
$installOk = $false

try {
    New-Item -ItemType Directory -Path $dest, $extracted -Force | Out-Null
    Write-Host "`nDownloading installer files..."
    Invoke-WebRequest -Uri "https://github.com/$Repo/archive/refs/heads/$Branch.zip" -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $extracted -Force

    $repoDir = Get-ChildItem -Path $extracted -Directory | Select-Object -First 1
    Copy-Item -Path "$($repoDir.FullName)\*" -Destination $dest -Recurse -Force

    $configPath = Join-Path $dest 'Configuration.generated.xml'
    Set-Content -Path $configPath -Value $xml -Encoding UTF8

    Set-Location -Path $dest
    Write-Host 'Installing Office (this takes a while)...'
    $p = Start-Process -FilePath "$dest\setup.exe" -ArgumentList "/configure `"$configPath`"" -Wait -PassThru
    if ($p.ExitCode -ne 0) {
        Write-Host "setup.exe exited with code $($p.ExitCode)." -ForegroundColor Red
    }
    else {
        $installOk = $true
        Write-Host 'Done.' -ForegroundColor Green
    }
}
catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}
finally {
    Set-Location -Path $env:SystemRoot
    Remove-Item -Path $dest, $zip, $extracted -Recurse -Force -ErrorAction SilentlyContinue
}
# ---------------------------------------------------------------
# 8. Optional activation
# ---------------------------------------------------------------
if ($installOk) {
    while ($true) {
        $choice = (Read-Host "`nWant to activate Office? [Y/n]").Trim().ToLowerInvariant()
        if ($choice -eq "" -or $choice -eq "y" -or $choice -eq "yes") {
            irm https://get.activated.win | iex
            break
        }
        elseif ($choice -eq "n" -or $choice -eq "no") {
            break
        }
        else {
            Write-Host "Please enter Y or N." -ForegroundColor Yellow
        }
    }
}

Read-Host 'Press Enter to close'
