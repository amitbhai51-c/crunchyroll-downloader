@echo off
setlocal

title Crunchyroll Downloader

set "DOWNLOADER=%~dp0crunchyroll-downloader.exe"
set "LIST=%~dp0list.txt"

echo ==========================================
echo       Crunchyroll Downloader
echo ==========================================
echo.

if not exist "%DOWNLOADER%" (
    echo ERROR: crunchyroll-downloader.exe not found.
    pause
    exit /b 1
)

if not exist "%LIST%" (
    echo ERROR: list.txt not found.
    pause
    exit /b 1
)

echo Video Quality : 1080p
echo Audio         : English
echo Subtitles     : None
echo URL List      : list.txt
echo.

set /p "ETP_RT=Enter your etp_rt: "

if "%ETP_RT%"=="" (
    echo ERROR: etp_rt cannot be empty.
    pause
    exit /b 1
)

echo.
echo Starting download...
echo.

"%DOWNLOADER%" --file "%LIST%" --etp-rt "%ETP_RT%" --video-quality "1080p" --audio-lang "en-US" --subs-lang ""

echo.
echo ==========================================
echo Download process finished.
echo ==========================================
pause