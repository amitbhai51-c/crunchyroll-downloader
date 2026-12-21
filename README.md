# Crunchyroll Downloader — Windows Edition

A command-line Go project with convenient Windows launchers for working with individual episodes, seasons, and URL lists. Completed files are stored in MKV format.

> [!IMPORTANT]
> This is an unofficial project, not affiliated with Crunchyroll. Use it only for content you are authorized to download and in accordance with applicable law and service terms. Account access or a subscription alone does not necessarily grant permission to download or redistribute media. Never share account tokens or private credentials.

## Features

- Interactive Windows launchers for an episode or a specific season
- Batch mode using a text file containing one URL per line
- 1080p, 720p, 480p and 360p quality choices in the interactive launchers
- English or Hindi audio in the interactive launchers, subject to availability
- Additional audio, subtitle and caption settings available through the CLI
- Automatic series folders under `D:\Anime`
- Progress display, parallel segment processing and retry/backoff
- MKV output with episode metadata

## Windows quick start

1. Open the [latest release](https://github.com/amitbhai51-c/crunchyroll-downloader/releases/latest) and download the Windows x64 ZIP.
2. Extract it into a folder you can write to.
3. Install FFmpeg and make sure `ffmpeg.exe` is available on your PATH.
4. Ensure the D: drive exists and you have permission to write to it.
5. Configure the authorized client environment variable described below.
6. Use the launcher that fits your task (see the table below).

### Requirements

| Component | Needed for |
| --- | --- |
| Windows 10/11 x64 | Prebuilt Windows executable and launchers |
| [FFmpeg](https://www.ffmpeg.org/download.html) | Media processing and MKV output |
| [Go 1.25+](https://go.dev/dl/) | Building from source only; not required for the prebuilt executable |
| Authorized Crunchyroll account | Authentication via the account's `etp_rt` value |
| Authorized client configuration | Supply your own authorized client authorization header in the `CRUNCHYROLL_CLIENT_AUTHORIZATION` environment variable before running |
| Authorized media device credentials | Required by the existing media-processing implementation; not bundled or distributed |

To install FFmpeg on Windows using Winget:

```powershell
winget install --exact --id Gyan.FFmpeg --source winget
```

Open a new terminal and verify:

```powershell
ffmpeg -version
```

### Client configuration

The original source contained an embedded authorization credential. For safe public distribution, this edition no longer includes it. You must supply your own authorized client configuration via the environment variable `CRUNCHYROLL_CLIENT_AUTHORIZATION`. Do not share or upload its value. If you do not have authorized credentials, use the official service instead.

### How do I get my `etp_rt` cookie?

Only use your own authorized account.

1. Go to [Crunchyroll](https://www.crunchyroll.com/) and sign in to your account.
2. Open Developer Tools by pressing `F12` or `Ctrl + Shift + I`.
3. Find cookies in your browser:
   - **Chrome, Brave, or Edge:** Open **Application** → **Storage** → **Cookies**.
   - **Firefox:** Open **Storage** → **Cookies**.
4. Select the Crunchyroll domain and search for `etp_rt`.
5. Copy the cookie's **Value** and provide it privately to your local launcher when requested.

![Illustrative developer tools view showing the etp_rt cookie with its value redacted](docs/etp-rt-cookie-example.svg)

> [!CAUTION]
> Your `etp_rt` cookie is an account authentication credential. Treat it like a password. Never share its value, include it in screenshots, or commit your `.etp_rt` file to GitHub.

### Launchers

| File | Purpose | Settings |
| --- | --- | --- |
| `ebash.cmd` | Individual episode | Select video quality and English/Hindi audio |
| `sbash.cmd` | Specific season | Select quality, audio and season number |
| `bash.cmd` | Batch URL list | Uses `list.txt`, 1080p, English audio, no subtitles |

Add one authorized URL per line to `list.txt` for batch mode. The interactive launchers may save the account token locally in a plaintext file named `.etp_rt`; delete it to remove the saved token. Do not upload that file or paste its contents into issues.

The packaged binary supports additional command-line options. View its built-in help from Command Prompt:

```bat
crunchyroll-downloader.exe --help
```

Only select audio, captions and resolutions available for the relevant authorized content.

## Output directory

This custom build uses a fixed destination independent of the launcher and current working directory:

```text
D:\Anime\<Series Name>\
```

The application creates folders automatically. Temporary processing files still use the system temporary directory. A Linux build under WSL expects the Windows D: drive mounted at `/mnt/d`; ordinary native Linux and macOS output destinations are not supported by this customization.

## Building from source

Install Go 1.25 or newer and FFmpeg. Then in Command Prompt or PowerShell:

```powershell
git clone https://github.com/amitbhai51-c/crunchyroll-downloader.git
cd crunchyroll-downloader
go mod download
go build -o crunchyroll-downloader.exe .
go test ./...
```

## Troubleshooting

- **FFmpeg not found:** verify `ffmpeg -version` from a new terminal.
- **Executable missing:** extract the Windows ZIP fully, or build the executable from source.
- **Output directory error:** verify that D: exists, has sufficient space, and is writable.
- **Authentication error:** check your account's authentication status. If an outdated token was saved locally, delete `.etp_rt` and use your current authorized credentials.
- **Audio or quality unavailable:** choose an available track and resolution.
- **Rate limit:** stop and wait before retrying; do not attempt to evade the service's limits.

## Privacy and security

Release packages intentionally exclude saved account tokens, private keys and device provisioning files. Never commit these files, share tokens, or post unredacted debug logs. No saved account token or private device credentials are included in this repository. The original hard-coded authorization credential has been removed; the release is rebuilt from the sanitized source.

## Credits and license

Based on [CuteTenshii/crunchyroll-downloader](https://github.com/CuteTenshii/crunchyroll-downloader), with Windows launchers and a fixed D-drive destination in this customization. Original copyright and MIT license are preserved in [LICENSE.txt](LICENSE.txt).

This project is provided as-is, without warranties.
