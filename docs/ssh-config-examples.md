# SSH Configuration Examples

## Basic SSH Configuration

### Client Configuration (~/.ssh/config)

#### Minimal Configuration
```ssh_config
Host *
    ForwardX11 yes
    ForwardX11Trusted yes
```

#### Recommended Configuration
```ssh_config
Host *
    # X11 Forwarding
    ForwardX11 yes
    ForwardX11Trusted yes
    ForwardX11Timeout 596h

    # Connection optimization
    Compression yes
    ControlMaster auto
    ControlPath ~/.ssh/sockets/%r@%h-%p
    ControlPersist 600

    # Security
    ServerAliveInterval 60
    ServerAliveCountMax 3

    # Display forwarding
    RemoteForward localhost:6000 localhost:6000
    SendEnv DISPLAY
```

#### Windows-Specific Configuration
```ssh_config
Host *
    ForwardX11 yes
    ForwardX11Trusted yes
    SetEnv DISPLAY 192.168.1.100:10.0
    SendEnv DISPLAY
```

### Server Configuration (/etc/ssh/sshd_config)

#### Basic Configuration
```ssh_config
# Enable X11 forwarding
X11Forwarding yes
X11DisplayOffset 10
X11UseLocalhost no

# Security settings
PasswordAuthentication yes
PubkeyAuthentication yes
```

#### Recommended Configuration
```ssh_config
# X11 Forwarding
X11Forwarding yes
X11DisplayOffset 10
X11UseLocalhost no
X11AuthLocation /usr/bin/xauth

# Connection settings
MaxSessions 100
MaxStartups 30:30:100

# Security
PasswordAuthentication yes
PubkeyAuthentication yes
PermitRootLogin no
AllowTcpForwarding yes
GatewayPorts no

# Performance
Compression yes
UseDNS no
```

## Host-Specific Configurations

### Development Server
```ssh_config
Host dev-server
    HostName 192.168.1.100
    User developer
    ForwardX11 yes
    ForwardX11Trusted yes
    SetEnv DISPLAY 192.168.1.50:10.0
    IdentityFile ~/.ssh/id_ed25519_dev
```

### Production Server
```ssh_config
Host prod-server
    HostName prod.example.com
    User admin
    ForwardX11 yes
    ForwardX11Trusted yes
    Port 2222
    IdentityFile ~/.ssh/id_ed25519_prod
    ServerAliveInterval 120
```

### WSL2 Instance
```ssh_config
Host wsl-ubuntu
    HostName localhost
    Port 2222
    User username
    ForwardX11 yes
    ForwardX11Trusted yes
    SetEnv DISPLAY localhost:10.0
```

### Remote Server (VPN)
```ssh_config
Host remote-server
    HostName 10.0.0.100
    User remoteuser
    ForwardX11 yes
    ForwardX11Trusted yes
    ForwardX11Timeout 596h
    ServerAliveInterval 120
    Compression yes
    ProxyJump gateway-server
```

## Environment-Specific Configurations

### Home Network
```ssh_config
Match exec "ip route | grep -q '192.168.1.0/24'"
    Host *
        ForwardX11 yes
        ForwardX11Trusted yes
        SetEnv DISPLAY 192.168.1.50:10.0
        Compression no
```

### Work Network
```ssh_config
Match exec "ip route | grep -q '10.0.0.0/24'"
    Host *
        ForwardX11 yes
        ForwardX11Trusted yes
        SetEnv DISPLAY 10.0.0.50:10.0
        Compression yes
```

### VPN Connection
```ssh_config
Match exec "nmcli connection show --active | grep -q 'vpn'"
    Host *
        ForwardX11 yes
        ForwardX11Trusted yes
        ForwardX11Timeout 596h
        ServerAliveInterval 60
```

## Advanced SSH Configuration

### Multi-Hop SSH with X11
```ssh_config
Host target-server
    HostName internal.example.com
    User internaluser
    ForwardX11 yes
    ForwardX11Trusted yes
    ProxyJump gateway-server

Host gateway-server
    HostName gateway.example.com
    User gatewayuser
    ForwardX11 yes
    ForwardX11Trusted yes
```

### SSH with SOCKS Proxy
```ssh_config
Host *
    ForwardX11 yes
    ForwardX11Trusted yes
    ProxyCommand nc -X 5 -x proxy.example.com:1080 %h %p
```

### SSH Connection Multiplexing
```ssh_config
Host *
    ControlMaster auto
    ControlPath ~/.ssh/sockets/%r@%h-%p
    ControlPersist 600
    ForwardX11 yes
    ForwardX11Trusted yes
```

## Windows OpenSSH Configuration

### Windows SSH Config Location
```
C:\Users\Username\.ssh\config
```

### PowerShell Profile Integration
Add this to your PowerShell profile (`$PROFILE`):
```powershell
# X11 Forwarding functions
function Set-X11Display {
    param([string]$TargetIP = "192.168.1.50")
    $env:DISPLAY = "$TargetIP`:10.0"
    Write-Host "DISPLAY set to: $($env:DISPLAY)" -ForegroundColor Green
}

function ssh-x11 {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Args)
    Set-X11Display
    ssh @Args
}
```

### Windows Terminal Settings
Add this to your Windows Terminal settings.json:
```json
{
    "profiles": {
        "defaults": {
            "environment": {
                "DISPLAY": "192.168.1.50:10.0"
            }
        }
    }
}
```

## SSH Command Line Examples

### Basic X11 Forwarding
```bash
ssh -X username@hostname
```

### Trusted X11 Forwarding
```bash
ssh -Y username@hostname
```

### With Specific Display
```bash
ssh -X -o SetEnv="DISPLAY=192.168.1.50:10.0" username@hostname
```

### With Compression
```bash
ssh -X -C username@hostname
```

### Verbose Output for Debugging
```bash
ssh -X -v username@hostname
```

### Using Specific SSH Key
```bash
ssh -X -i ~/.ssh/custom_key username@hostname
```

### Custom Port with X11
```bash
ssh -X -p 2222 username@hostname
```

## Configuration Testing

### Test SSH Configuration
```bash
# Test configuration syntax
ssh -T username@hostname exit

# Test X11 forwarding specifically
ssh -X -v username@hostname 2>&1 | grep -i x11
```

### Verify X11 Forwarding
```bash
# Connect and check environment
ssh -X username@hostname
echo $DISPLAY
xclock
```

### Test Connection Multiplexing
```bash
# First connection
ssh -X username@hostname

# Second connection (should be instant)
ssh -X username@hostname
```

## Security Best Practices

### SSH Key Management
```bash
# Generate ED25519 key (recommended)
ssh-keygen -t ed25519 -C "your_email@example.com"

# Generate RSA key (fallback)
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"

# Copy key to remote server
ssh-copy-id -i ~/.ssh/id_ed25519.pub username@hostname
```

### SSH Agent Configuration
```bash
# Start SSH agent
eval "$(ssh-agent -s)"

# Add key to agent
ssh-add ~/.ssh/id_ed25519

# Check loaded keys
ssh-add -l
```

### Restrictive Configuration
```ssh_config
Host production-server
    HostName prod.example.com
    User admin
    ForwardX11 yes
    ForwardX11Trusted yes
    IdentityFile ~/.ssh/id_ed25519_prod
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    ChallengeResponseAuthentication no
    PubkeyAuthentication yes
    IdentitiesOnly yes
    ServerAliveInterval 120
    Compression yes
```

## Troubleshooting SSH Configuration

### Common Issues

#### "X11 forwarding request failed"
```bash
# Check server configuration
ssh -X -v username@hostname 2>&1 | grep "X11"

# Verify server allows X11
cat /etc/ssh/sshd_config | grep X11Forwarding
```

#### "Can't open display"
```bash
# Check DISPLAY variable
echo $DISPLAY

# Test X11 connection
xdpyinfo -display $DISPLAY

# Check SSH connection
echo $SSH_CONNECTION
```

#### "Connection refused"
```bash
# Check SSH service
sudo systemctl status ssh

# Restart SSH service
sudo systemctl restart ssh
```

### Debug Commands
```bash
# Full SSH debug output
ssh -X -v username@hostname

# Test specific configuration
ssh -F ~/.ssh/config username@hostname

# Check loaded keys
ssh-add -l

# Test SSH connection only
ssh -T username@hostname
```

## Migration from PuTTY

### Export PuTTY Settings
1. Open PuTTY
2. Load your session
3. Go to Connection → SSH → X11
4. Note the X11 forwarding settings
5. Apply equivalent settings in SSH config

### PuTTY to SSH Config Mapping
| PuTTY Setting | SSH Config Equivalent |
|--------------|----------------------|
| Enable X11 forwarding | `ForwardX11 yes` |
| X display location | `SetEnv DISPLAY IP:10.0` |
| X authentication | `ForwardX11Trusted yes` |
| Connection data → Host name | `HostName hostname` |
| Connection data → Port | `Port port_number` |
| Connection → SSH → Auth → Private key | `IdentityFile ~/.ssh/key` |

### Session Migration
Create SSH config entries for each PuTTY session:
```ssh_config
Host old-putty-session
    HostName old-server.example.com
    User username
    ForwardX11 yes
    ForwardX11Trusted yes
    SetEnv DISPLAY 192.168.1.50:10.0
    Port 22
    IdentityFile ~/.ssh/converted_key.ppk
```

## Configuration Management

### Version Control Your Config
```bash
# Initialize a repository for your SSH config
mkdir -p ~/dotfiles/ssh
cp ~/.ssh/config ~/dotfiles/ssh/
cd ~/dotfiles
git init
git add .
git commit -m "Add SSH configuration with X11 forwarding"
```

### Conditional Configuration
```ssh_config
# Only apply X11 settings on specific networks
Match exec "ping -c 1 192.168.1.1 &>/dev/null"
    Host *
        ForwardX11 yes
        ForwardX11Trusted yes
        SetEnv DISPLAY 192.168.1.50:10.0
```

### Dynamic Configuration
```bash
# Script to update SSH config based on network
#!/bin/bash
CONFIG_FILE="$HOME/.ssh/config"
CURRENT_IP=$(ip route | grep default | awk '{print $3}' | cut -d'.' -f1-3).1

sed -i "s/SetEnv DISPLAY.*/SetEnv DISPLAY $CURRENT_IP:10.0/" "$CONFIG_FILE"
echo "Updated DISPLAY to $CURRENT_IP:10.0"
```

These configuration examples provide comprehensive coverage for different X11 forwarding scenarios and network environments.