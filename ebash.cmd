@echo off
setlocal DisableDelayedExpansion
set "SBASH_CMD_PATH=%~f0"
powershell.exe -NoLogo -NoProfile -Command "$source=[IO.File]::ReadAllText($env:SBASH_CMD_PATH); $marker=':__SBASH_PS__'; $start=$source.LastIndexOf($marker); if ($start -lt 0) { exit 1 }; & ([scriptblock]::Create($source.Substring($start+$marker.Length)))"
set "SBASH_EXIT=%ERRORLEVEL%"
if not "%SBASH_EXIT%"=="0" pause
exit /b %SBASH_EXIT%
:__SBASH_PS__
# Windows PowerShell 5.1 / PowerShell 7
# Single episode downloader. Place beside crunchyroll-downloader.exe.
$ScriptDir = [IO.Path]::GetDirectoryName($env:SBASH_CMD_PATH)
$Downloader = Join-Path $ScriptDir 'crunchyroll-downloader.exe'
$EtpFile = Join-Path $ScriptDir '.etp_rt'

Clear-Host
Write-Host "========================================"
Write-Host "  Crunchyroll Single Episode Downloader"
Write-Host "========================================"
Write-Host ""

if (-not (Test-Path -LiteralPath $Downloader -PathType Leaf)) {
    Write-Host "Error: crunchyroll-downloader.exe was not found beside this script." -ForegroundColor Red
    Write-Host "Build it first with: go build -o crunchyroll-downloader.exe"
    exit 1
}

function Read-HiddenToken {
    param([string]$Prompt)
    $secureToken = Read-Host -Prompt $Prompt -AsSecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureToken)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    }
    finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
        $secureToken.Dispose()
    }
}

function Save-Token {
    param([string]$Token)
    [IO.File]::WriteAllText($EtpFile, $Token, [Text.UTF8Encoding]::new($false))
}

if ((Test-Path -LiteralPath $EtpFile -PathType Leaf) -and ((Get-Item -LiteralPath $EtpFile -Force).Length -gt 0)) {
    $EtpRt = [IO.File]::ReadAllText($EtpFile).Trim()
    Write-Host "Saved etp-rt found."
    Write-Host "Using saved etp-rt."
}
else {
    Write-Host "No saved etp-rt found."
    $EtpRt = Read-HiddenToken "Enter etp-rt"
    if ([string]::IsNullOrWhiteSpace($EtpRt)) {
        Write-Host "Error: etp-rt cannot be empty." -ForegroundColor Red
        exit 1
    }
    Save-Token $EtpRt
    Write-Host "etp-rt saved."
}
Write-Host ""

Write-Host "Select video quality:"
Write-Host "1) 1080p"
Write-Host "2) 720p"
Write-Host "3) 480p"
Write-Host "4) 360p"
$qualityChoice = Read-Host "Enter choice [1-4]"
switch ($qualityChoice) {
    '1' { $VideoQuality = '1080p' }
    '2' { $VideoQuality = '720p' }
    '3' { $VideoQuality = '480p' }
    '4' { $VideoQuality = '360p' }
    default { Write-Host "Invalid quality selection." -ForegroundColor Red; exit 1 }
}

Write-Host ""
Write-Host "Select audio language:"
Write-Host "1) English (en-US)"
Write-Host "2) Hindi (hi-IN)"
$languageChoice = Read-Host "Enter choice [1-2]"
switch ($languageChoice) {
    '1' { $AudioLang = 'en-US' }
    '2' { $AudioLang = 'hi-IN' }
    default { Write-Host "Invalid language selection." -ForegroundColor Red; exit 1 }
}

Write-Host ""
$EpisodeUrl = Read-Host "Enter Crunchyroll episode URL"
if ([string]::IsNullOrWhiteSpace($EpisodeUrl)) {
    Write-Host "Error: episode URL cannot be empty." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================"
Write-Host "Download Configuration"
Write-Host "========================================"
Write-Host "Quality : $VideoQuality"
Write-Host "Audio   : $AudioLang"
Write-Host "Subs    : None"
Write-Host "URL     : $EpisodeUrl"
Write-Host "========================================"
Write-Host ""

# PowerShell 5.1 uses legacy argument passing and needs explicit quotes
# to preserve the empty subtitle-language argument.
if (Test-Path Variable:PSNativeCommandArgumentPassing) {
    $PSNativeCommandArgumentPassing = 'Legacy'
}
$DownloaderArgs = @(
    '--url', $EpisodeUrl,
    '--etp-rt', $EtpRt,
    '--video-quality', $VideoQuality,
    '--audio-lang', $AudioLang,
    '--subs-lang', '""'
)

$tempOutput = [IO.Path]::GetTempFileName()
$exitCode = 1
try {
    & $Downloader @DownloaderArgs 2>&1 |
        ForEach-Object { $_.ToString() } |
        Tee-Object -FilePath $tempOutput
    $exitCode = $LASTEXITCODE

    if (Select-String -LiteralPath $tempOutput -Pattern 'invalid.*token|invalid.*etp|expired|unauthorized|authentication.*failed|\b401\b|access.*token.*invalid' -Quiet) {
        Write-Host ""
        Write-Host "Saved etp-rt appears to be invalid/expired." -ForegroundColor Yellow
        $newEtp = Read-HiddenToken "Enter new etp-rt"
        if (-not [string]::IsNullOrWhiteSpace($newEtp)) {
            Save-Token $newEtp
            Write-Host "New etp-rt saved."
            Write-Host "Run this script again to retry."
        }
        else {
            Write-Host "No new etp-rt entered."
        }
    }
}
finally {
    Remove-Item -LiteralPath $tempOutput -Force -ErrorAction SilentlyContinue
}
exit $exitCode
