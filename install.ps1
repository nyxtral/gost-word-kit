param(
    [switch]$SkipSystemTools
)

$ErrorActionPreference = "Stop"

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PluginName = "gost-word-kit"
$TargetDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\$PluginName"

Write-Host "=== 1. Installing Antigravity plugin to $TargetDir ===" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

$normSrc = [System.IO.Path]::GetFullPath($RepoDir).TrimEnd('\')
$normDst = [System.IO.Path]::GetFullPath($TargetDir).TrimEnd('\')

if ($normSrc -ieq $normDst) {
    Write-Host "[OK] Repo is already in the Antigravity plugins directory; skipping copy." -ForegroundColor Green
} else {
    foreach ($item in @("plugin.json", "README.md", "requirements.txt", "rules", "skills")) {
        $src = Join-Path $RepoDir $item
        $dst = Join-Path $TargetDir $item
        if (Test-Path $dst) {
            Remove-Item -Recurse -Force $dst
        }
        Copy-Item -Recurse -Force $src $dst
    }
    Write-Host "[OK] Plugin files copied." -ForegroundColor Green
}

Write-Host "`n=== 2. Installing Python dependencies ===" -ForegroundColor Cyan
if (Get-Command python -ErrorAction SilentlyContinue) {
    & python -m pip install --quiet -r (Join-Path $RepoDir "requirements.txt")
    Write-Host "[OK] Python packages installed." -ForegroundColor Green
} else {
    Write-Host "[WARN] Python not found in PATH. Install Python 3.11+ first." -ForegroundColor Yellow
}

Write-Host "`n=== 3. Installing Node.js docx package ===" -ForegroundColor Cyan
if (Get-Command npm -ErrorAction SilentlyContinue) {
    $hasDocx = $false
    try {
        & node -e "require('docx')" 2>$null
        if ($LASTEXITCODE -eq 0) { $hasDocx = $true }
    } catch {}
    if (-not $hasDocx) {
        & npm install -g docx --silent
    }
    Write-Host "[OK] Node.js docx ready." -ForegroundColor Green
} else {
    Write-Host "[WARN] Node.js / npm not found. Needed for generating new .docx via docx-js." -ForegroundColor Yellow
}

if (-not $SkipSystemTools) {
    Write-Host "`n=== 4. Checking system CLI tools (pandoc, LibreOffice, Poppler) ===" -ForegroundColor Cyan
    $hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)

    $tools = @(
        @{ Cmd = "pandoc";   WingetId = "JohnMacFarlane.Pandoc";           Label = "Pandoc" },
        @{ Cmd = "soffice";  WingetId = "TheDocumentFoundation.LibreOffice"; Label = "LibreOffice" },
        @{ Cmd = "pdftoppm"; WingetId = "oschwartz10612.Poppler";          Label = "Poppler (pdftoppm)" }
    )

    foreach ($t in $tools) {
        $found = [bool](Get-Command $t.Cmd -ErrorAction SilentlyContinue)
        if (-not $found -and $t.Cmd -eq "soffice" -and (Test-Path "C:\Program Files\LibreOffice\program\soffice.exe")) {
            $found = $true
        }
        if ($found) {
            Write-Host "[OK] $($t.Label) already installed." -ForegroundColor Green
        } elseif ($hasWinget) {
            Write-Host "[INFO] Installing $($t.Label) via winget..." -ForegroundColor Yellow
            & winget install --id $t.WingetId --exact --silent --accept-package-agreements --accept-source-agreements
        } else {
            Write-Host "[MISSING] $($t.Label) not found and winget unavailable." -ForegroundColor Yellow
        }
    }
}

Write-Host "`n=== 5. Verification summary ===" -ForegroundColor Cyan
$checks = @(
    @{ Name = "Plugin manifest"; Ok = (Test-Path (Join-Path $TargetDir "plugin.json")) },
    @{ Name = "Rules (AGENTS.md)"; Ok = (Test-Path (Join-Path $TargetDir "rules\AGENTS.md")) },
    @{ Name = "Skills (docx, word-formula-omml, humanizer, guap-vkr)"; Ok = (
        (Test-Path (Join-Path $TargetDir "skills\docx\SKILL.md")) -and
        (Test-Path (Join-Path $TargetDir "skills\word-formula-omml\SKILL.md")) -and
        (Test-Path (Join-Path $TargetDir "skills\humanizer\SKILL.md")) -and
        (Test-Path (Join-Path $TargetDir "skills\guap-vkr\SKILL.md"))
    )},
    @{ Name = "Python (lxml, defusedxml, python-docx)"; Ok = (& { try { & python -c "import lxml, defusedxml, docx" 2>$null; $LASTEXITCODE -eq 0 } catch { $false } }) },
    @{ Name = "Pandoc"; Ok = [bool](Get-Command pandoc -ErrorAction SilentlyContinue) },
    @{ Name = "LibreOffice (soffice)"; Ok = ([bool](Get-Command soffice -ErrorAction SilentlyContinue) -or (Test-Path "C:\Program Files\LibreOffice\program\soffice.exe")) },
    @{ Name = "Poppler (pdftoppm)"; Ok = [bool](Get-Command pdftoppm -ErrorAction SilentlyContinue) }
)

foreach ($c in $checks) {
    $tag = if ($c.Ok) { "[OK]" } else { "[MISSING]" }
    $color = if ($c.Ok) { "Green" } else { "Yellow" }
    Write-Host "$tag $($c.Name)" -ForegroundColor $color
}

Write-Host "`nDone. Antigravity discovers the plugin automatically on the next turn." -ForegroundColor Cyan
