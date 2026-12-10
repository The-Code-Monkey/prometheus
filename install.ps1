# install.ps1 — Native Windows PowerShell one-line installer for prometheus (prom)
$ErrorActionPreference = "Stop"

$RepoOwner = if ($env:PROMETHEUS_REPO_OWNER) { $env:PROMETHEUS_REPO_OWNER } else { "The-Code-Monkey" }
$RepoName = if ($env:PROMETHEUS_REPO_NAME) { $env:PROMETHEUS_REPO_NAME } else { "prometheus" }
$RepoBranch = if ($env:PROMETHEUS_REPO_BRANCH) { $env:PROMETHEUS_REPO_BRANCH } else { "main" }
$CacheBuster = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$RepoRaw = "https://raw.githubusercontent.com/$RepoOwner/$RepoName/$RepoBranch/prometheus?$CacheBuster"

$InstallDir = if ($env:PROMETHEUS_INSTALL_DIR) { $env:PROMETHEUS_INSTALL_DIR } else { "$env:LOCALAPPDATA\Programs\prometheus" }
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

$ScriptPath = Join-Path $InstallDir "prometheus"
$TmpPath = "$ScriptPath.tmp"

Write-Host "Installing prometheus (shorthand: prom) to $InstallDir..."

try {
    Invoke-WebRequest -Uri $RepoRaw -OutFile $TmpPath -UseBasicParsing
    Move-Item -Force -Path $TmpPath -Destination $ScriptPath
} catch {
    if (Test-Path $TmpPath) { Remove-Item -Force $TmpPath }
    Write-Error "Failed to download prometheus from $RepoRaw. $_"
    exit 1
}

# Create .cmd shims for both 'prometheus' and 'prom'
$CmdWrapper = @"
@echo off
setlocal
for /f "delims=" %%i in ('where sh.exe 2^>nul') do (
    "%%i" "%~dp0prometheus" %*
    exit /b %errorlevel%
)
if exist "%ProgramFiles%\Git\bin\sh.exe" (
    "%ProgramFiles%\Git\bin\sh.exe" "%~dp0prometheus" %*
    exit /b %errorlevel%
)
if exist "%LocalAppData%\Programs\Git\bin\sh.exe" (
    "%LocalAppData%\Programs\Git\bin\sh.exe" "%~dp0prometheus" %*
    exit /b %errorlevel%
)
echo Error: Git Bash (sh.exe) is required on Windows. Install Git for Windows: https://git-scm.com/download/win
exit /b 1
"@

Set-Content -Path (Join-Path $InstallDir "prometheus.cmd") -Value $CmdWrapper -Encoding ASCII
Set-Content -Path (Join-Path $InstallDir "prom.cmd") -Value $CmdWrapper -Encoding ASCII

# Add to User PATH if not already present
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $UserPath) { $UserPath = "" }

if ($UserPath.Split(';') -notcontains $InstallDir) {
    $NewPath = if ($UserPath.EndsWith(';') -or $UserPath -eq "") { "$UserPath$InstallDir" } else { "$UserPath;$InstallDir" }
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    Write-Host " -> Added $InstallDir to User PATH."
}

Write-Host "`nSuccess! prometheus (alias: prom) is installed."
Write-Host "Open a new terminal window and test with:`n  prom --help"
