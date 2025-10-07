# Windows SSH + VcXsrv Setup Script
# Run this in PowerShell on your Windows machine

Write-Host "Setting up Windows SSH for X11 forwarding..." -ForegroundColor Green

# Get the local IP address
$localIP = (Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Ethernet*","Wi-Fi*" | Where-Object {$_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.*"} | Select-Object -First 1).IPAddress

if (-not $localIP) {
    Write-Host "Could not detect local IP address. Please manually set your IP." -ForegroundColor Yellow
    $localIP = Read-Host "Enter your Windows IP address"
}

Write-Host "Detected local IP: $localIP" -ForegroundColor Cyan

# Create or update SSH config
$sshConfigPath = "$env:USERPROFILE\.ssh\config"
$sshConfigDir = Split-Path $sshConfigPath -Parent

if (-not (Test-Path $sshConfigDir)) {
    New-Item -ItemType Directory -Path $sshConfigDir -Force | Out-Null
}

# Create SSH config content
$sshConfig = @"
Host *
    User ned
    ForwardX11 yes
    ForwardX11Trusted yes
    RemoteForward localhost:6000 localhost:6000
    SendEnv DISPLAY
    SetEnv DISPLAY $localIP`:10.0

# You can also set per-host configurations:
# Host ubuntu-server
#     HostName your-server-ip
#     User your-username
#     ForwardX11 yes
#     SetEnv DISPLAY $localIP`:10.0
"@

# Write SSH config
$sshConfig | Out-File -FilePath $sshConfigPath -Encoding UTF8

Write-Host "SSH config created at: $sshConfigPath" -ForegroundColor Green

# Create PowerShell profile for automatic DISPLAY setup
$profilePath = $PROFILE.CurrentUserCurrentHost
$profileDir = Split-Path $profilePath -Parent

if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

$profileContent = @"
# X11 Forwarding Setup for SSH
function Set-X11Display {
    param(
        [string]`$TargetIP = ""
    )

    if (`$TargetIP -eq "") {
        `$TargetIP = "$localIP"
    }

    `$env:DISPLAY = "`$TargetIP`:10.0"
    Write-Host "DISPLAY set to: `$env:DISPLAY" -ForegroundColor Green
}

# Auto-set DISPLAY when starting PowerShell
Set-X11Display

# SSH wrapper function
function ssh-x11 {
    param(
        [Parameter(ValueFromRemainingArguments=`$true)]
        [string[]]`$Args
    )

    Set-X11Display
    ssh @Args
}

# Write-Host "X11 forwarding initialized. DISPLAY: `$env:DISPLAY" -ForegroundColor Cyan
"@

# Add to profile if not already present
if (-not (Test-Path $profilePath)) {
    $profileContent | Out-File -FilePath $profilePath -Encoding UTF8
    Write-Host "PowerShell profile created at: $profilePath" -ForegroundColor Green
} else {
    $existingContent = Get-Content $profilePath -Raw
    if ($existingContent -notmatch "Set-X11Display") {
        $profileContent | Out-File -FilePath $profilePath -Append -Encoding UTF8
        Write-Host "X11 functions added to PowerShell profile" -ForegroundColor Green
    } else {
        Write-Host "X11 functions already exist in PowerShell profile" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Make sure VcXsrv is running with display :10" -ForegroundColor White
Write-Host "2. Start a new PowerShell session" -ForegroundColor White
Write-Host "3. Use: ssh-x11 username@hostname" -ForegroundColor White
Write-Host "4. Or manually: Set-X11Display; ssh username@hostname" -ForegroundColor White
Write-Host ""
Write-Host "Your local IP is: $localIP" -ForegroundColor Cyan
Write-Host "DISPLAY will be set to: $localIP`:10.0" -ForegroundColor Cyan