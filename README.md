# Thapathali Cover Generator

This project is a Python replica of a cover service of:
https://github.com/Jeeshan-Shrestha/bct-godfather

Generate lab cover PDFs from a DOCX template.

Main files:

- `cover_api.py` (CLI)
- `cover_api_server.py` (API + web UI)

Detailed CLI behavior, edge cases, and troubleshooting are in `info.md`.

## Quick Start

```bash
./cover_api.py --id="14"
```

## Requirements

- Python 3.9+
- LibreOffice

Install Python dependencies:

```bash
pip3 install -r requirements.txt
```

## API / UI

```bash
python3 cover_api_server.py
```

- `GET /health`
- `GET /` (web UI)
- `POST /generate`

Default URL: `http://127.0.0.1:8008`

## Windows one-liner

Run in **Admin** PowerShell. Needs LibreOffice at `C:\Program Files\LibreOffice\program\soffice.exe`. Every run pulls the latest code from `main`; only the LibreOffice/VC++/ngrok downloads are cached.

### Part 1: Self-Host (Local Only)

```powershell
$lo="C:\Program Files\LibreOffice\program\soffice.exe"; if (!(Test-Path $lo)) { throw "Install LibreOffice first (official installer). Expected: $lo" }; $cap=Get-WindowsCapability -Online -Name Media.MediaFeaturePack~~~~0.0.1.0 -ErrorAction SilentlyContinue; if ($cap -and $cap.State -ne "Installed") { Add-WindowsCapability -Online -Name Media.MediaFeaturePack~~~~0.0.1.0 | Out-Null }; $vc="$env:TEMP\vc_redist.x64.exe"; if (!(Test-Path $vc)) { Invoke-WebRequest -Uri "https://aka.ms/vs/17/release/vc_redist.x64.exe" -OutFile $vc }; Start-Process -FilePath $vc -ArgumentList "/install","/quiet","/norestart" -Wait; & $lo --version; $z="$env:USERPROFILE\lab_cover_api.zip"; $d="$env:USERPROFILE\lab_cover_api"; Invoke-WebRequest -Uri "https://github.com/anonyks/lab_cover_api/archive/refs/heads/main.zip" -OutFile $z; if (Test-Path $d) { Remove-Item $d -Recurse -Force }; Expand-Archive $z -DestinationPath $d -Force; $app=(Get-ChildItem $d -Directory | Select-Object -First 1).FullName; cd $app; py -m pip install -r requirements.txt -q; py cover_api_server.py
```

- **Access:** `http://127.0.0.1:8008/` (local only)

### Part 2: Self-Host + ngrok (Public Access)

Replace `YOUR_NGROK_TOKEN`:

```powershell
$lo="C:\Program Files\LibreOffice\program\soffice.exe"; if (!(Test-Path $lo)) { throw "Install LibreOffice first (official installer). Expected: $lo" }; $cap=Get-WindowsCapability -Online -Name Media.MediaFeaturePack~~~~0.0.1.0 -ErrorAction SilentlyContinue; if ($cap -and $cap.State -ne "Installed") { Add-WindowsCapability -Online -Name Media.MediaFeaturePack~~~~0.0.1.0 | Out-Null }; $vc="$env:TEMP\vc_redist.x64.exe"; if (!(Test-Path $vc)) { Invoke-WebRequest -Uri "https://aka.ms/vs/17/release/vc_redist.x64.exe" -OutFile $vc }; Start-Process -FilePath $vc -ArgumentList "/install","/quiet","/norestart" -Wait; & $lo --version; $z="$env:USERPROFILE\lab_cover_api.zip"; $d="$env:USERPROFILE\lab_cover_api"; Invoke-WebRequest -Uri "https://github.com/anonyks/lab_cover_api/archive/refs/heads/main.zip" -OutFile $z; if (Test-Path $d) { Remove-Item $d -Recurse -Force }; Expand-Archive $z -DestinationPath $d -Force; $app=(Get-ChildItem $d -Directory | Select-Object -First 1).FullName; cd $app; py -m pip install -r requirements.txt -q; $n="$env:USERPROFILE\ngrok"; if (!(Test-Path "$n\ngrok.exe")) { New-Item -ItemType Directory -Force -Path $n | Out-Null; if (!(Test-Path "$n\ngrok.zip")) { Invoke-WebRequest -Uri "https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-windows-amd64.zip" -OutFile "$n\ngrok.zip" }; Expand-Archive "$n\ngrok.zip" -DestinationPath $n -Force }; & "$n\ngrok.exe" config add-authtoken YOUR_NGROK_TOKEN; Start-Process -FilePath py -ArgumentList "cover_api_server.py" -WorkingDirectory $app; Start-Sleep 2; & "$n\ngrok.exe" http 8008
```

- **Access:** Local `http://127.0.0.1:8008/` + Public ngrok URL (shown in terminal)

### Notes

- If LibreOffice still fails after Media Feature Pack, reboot once then re-run
