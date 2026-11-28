# Crossroads Express - one-shot setup for Windows
# Downloads portable Godot, clones the repo (WakaTime addon is already inside it),
# enables the addon, points WakaTime at Hackatime, and makes a desktop shortcut.
#
# Run:
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/fecstudios/crossroads-express/main/setup.ps1 | iex"
#
# Optional overrides (set before running):
#   $env:GODOT_VERSION = "4.5.1-stable"   # match the version the team uses (Help > About)
#   $env:CX_DIR        = "D:\dev"         # where to put everything (default: Documents)
#   $env:HACKATIME_KEY = "your-key"       # skips the password prompt and uses this key

# ---------- People (picked at start: 1 = Kuzey, 2 = Ozgur) ----------
# Ozgur: fill in your Name / Email, then run encrypt-key.ps1 (Kuzey has it) to add your encrypted key.
$CxPeople = @{
    "1" = @{ Name = "Kuzey G$([char]0xF6)kg$([char]0xF6)z"; Email = "kuzey.gokgoz@outlook.com"; Enc = "eqsq84q+z5L1+6/507N6igqNaBWwj9SoJwZFgAZ6kMs4EO9j2nyyT3rLb9w1+Idrs3SHi83hVCFt+HJoQg29LTTTUUxS9Y37XVY3vWkBsqA=" }
    "2" = @{ Name = "$([char]0xD6)zg$([char]0xFC)r"; Email = ""; Enc = "" }
}

# ---------- Encrypted Hackatime keys ----------
# Enc = Base64( salt[16] + iv[16] + AES-256-CBC ciphertext ), key = PBKDF2-SHA256(password, salt, 200000)
# Without the password the blob is useless to bots scraping public repos.
function Read-SecretText([string]$Prompt) {
    $sec = Read-Host $Prompt -AsSecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
}

function Unprotect-CxKey([string]$Blob, [string]$Password) {
    try {
        $raw = [Convert]::FromBase64String($Blob)
        $salt = $raw[0..15]; $iv = $raw[16..31]; $data = $raw[32..($raw.Length - 1)]
        $kdf = New-Object Security.Cryptography.Rfc2898DeriveBytes($Password, [byte[]]$salt, 200000, [Security.Cryptography.HashAlgorithmName]::SHA256)
        $aes = [Security.Cryptography.Aes]::Create()
        $aes.Key = $kdf.GetBytes(32); $aes.IV = [byte[]]$iv
        $plain = $aes.CreateDecryptor().TransformFinalBlock([byte[]]$data, 0, $data.Length)
        $text = [Text.Encoding]::UTF8.GetString($plain)
        if ($text -match '^[0-9a-fA-F-]{36}$') { return $text }
    } catch { }
    return $null
}

function Install-CrossroadsExpress {
    $ErrorActionPreference = "Stop"
    $ProgressPreference = "SilentlyContinue"   # makes downloads ~10x faster in Windows PowerShell
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    $who = Read-Host "Who are you? 1 = Kuzey, 2 = Ozgur"
    $Me = $CxPeople[$who]
    if (-not $Me) { Write-Host "Type 1 or 2." -ForegroundColor Red; return }
    Write-Host "Hi $($Me.Name)!" -ForegroundColor Green

    $RepoUrl    = "https://github.com/fecstudios/crossroads-express.git"
    $PluginPath = "res://addons/godot_super-wakatime/plugin.cfg"
    $HackatimeUrl = "https://hackatime.hackclub.com/api/hackatime/v1"
    $Root = if ($env:CX_DIR) { $env:CX_DIR } else { [Environment]::GetFolderPath("MyDocuments") }
    $Version = if ($env:GODOT_VERSION) { $env:GODOT_VERSION } else { "latest" }

    $GodotDir   = Join-Path $Root "Godot"
    $ProjectDir = Join-Path $Root "crossroads-express"
    New-Item -ItemType Directory -Force $Root, $GodotDir | Out-Null

    # ---------- 1. Godot ----------
    if ($Version -eq "latest") {
        Write-Host "[1/5] Finding latest Godot release..." -ForegroundColor Cyan
        try {
            $rel = Invoke-RestMethod "https://api.github.com/repos/godotengine/godot/releases/latest" `
                -Headers @{ "User-Agent" = "cx-setup" }
            $Version = $rel.tag_name
        } catch {
            Write-Host "GitHub API failed (rate limit on school network?)." -ForegroundColor Yellow
            $Version = Read-Host "Type the Godot version, e.g. 4.5.1-stable"
        }
    }
    $exeName = "Godot_v${Version}_win64.exe"
    $GodotExe = Join-Path $GodotDir $exeName

    if (Test-Path $GodotExe) {
        Write-Host "[1/5] Godot $Version already downloaded." -ForegroundColor Green
    } else {
        Write-Host "[1/5] Downloading Godot $Version (~60 MB)..." -ForegroundColor Cyan
        $zip = Join-Path $env:TEMP "$exeName.zip"
        Invoke-WebRequest "https://github.com/godotengine/godot/releases/download/$Version/$exeName.zip" -OutFile $zip
        Expand-Archive $zip -DestinationPath $GodotDir -Force
        Remove-Item $zip
    }

    # ---------- 2. Project ----------
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Host "Git is not installed. Install it from https://git-scm.com/download/win and run this again." -ForegroundColor Red
        return
    }
    if (Test-Path (Join-Path $ProjectDir ".git")) {
        Write-Host "[2/5] Project exists, pulling latest..." -ForegroundColor Cyan
        git -C $ProjectDir pull --rebase
    } else {
        Write-Host "[2/5] Cloning project..." -ForegroundColor Cyan
        git clone $RepoUrl $ProjectDir
        if ($LASTEXITCODE -ne 0) { Write-Host "Clone failed. Is the repo public and the URL right?" -ForegroundColor Red; return }
    }

    # Commit identity for THIS repo only (school PCs share one Windows account)
    $email = $Me.Email
    if (-not $email) { $email = Read-Host "Your GitHub email" }
    git -C $ProjectDir config --local user.name  $Me.Name
    git -C $ProjectDir config --local user.email $email

    # ---------- 3. Enable the WakaTime addon ----------
    $projFile = Join-Path $ProjectDir "project.godot"
    $proj = [IO.File]::ReadAllText($projFile)
    if ($proj.Contains($PluginPath)) {
        Write-Host "[3/5] WakaTime addon already enabled." -ForegroundColor Green
    } elseif ($proj -match "(?m)^\[editor_plugins\]") {
        Write-Host "[3/5] project.godot has other plugins - enable WakaTime by hand: Project > Project Settings > Plugins." -ForegroundColor Yellow
    } else {
        [IO.File]::AppendAllText($projFile, "`n[editor_plugins]`n`nenabled=PackedStringArray(`"$PluginPath`")`n")
        Write-Host "[3/5] WakaTime addon enabled (commit project.godot once so nobody has to do this again)." -ForegroundColor Green
    }

    # ---------- 4. Hackatime config (always rewritten for whoever is running) ----------
    $cfg = Join-Path $HOME ".wakatime.cfg"
    $key = $env:HACKATIME_KEY
    if (-not $key -and $Me.Enc) {
        for ($try = 1; $try -le 3 -and -not $key; $try++) {
            $pass = Read-SecretText "[4/5] Hackatime password (Enter to skip)"
            if (-not $pass) { break }
            $key = Unprotect-CxKey $Me.Enc $pass
            if (-not $key) { Write-Host "Wrong password." -ForegroundColor Red }
        }
    }
    if (-not $key) {
        Write-Host "[4/5] Get your API key from https://hackatime.hackclub.com/my/wakatime_setup" -ForegroundColor Cyan
        $key = Read-Host "Paste your Hackatime API key (Enter to skip)"
    }
    if ($key) {
        $text = "[settings]`napi_url = $HackatimeUrl`napi_key = $($key.Trim())`nheartbeat_rate_limit_seconds = 30`n"
        [IO.File]::WriteAllText($cfg, $text)   # UTF-8 without BOM
        Write-Host "[4/5] Hackatime set up for $($Me.Name)." -ForegroundColor Green
    } else {
        Write-Host "[4/5] Skipped - hours will NOT be tracked." -ForegroundColor Yellow
    }

    # ---------- 5. Shortcut + launch ----------
    $lnk = Join-Path ([Environment]::GetFolderPath("Desktop")) "Crossroads Express (Godot).lnk"
    $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $sc.TargetPath = $GodotExe
    $sc.Arguments = "-e --path `"$ProjectDir`""
    $sc.WorkingDirectory = $ProjectDir
    $sc.Save()
    Write-Host "[5/5] Desktop shortcut created. Opening Godot..." -ForegroundColor Green

    Start-Process $GodotExe -ArgumentList "-e", "--path", "`"$ProjectDir`""
}

Install-CrossroadsExpress
