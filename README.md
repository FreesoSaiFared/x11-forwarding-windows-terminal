# Windows Terminal + VcXsrv X11 Forwarding Setup

A complete solution to automate X11 forwarding for SSH connections from Windows Terminal to Ubuntu/WSL, replacing PuTTY's convenience with better flexibility and debugging tools.

## 🚀 Problem Solved

When migrating from PuTTY to Windows Terminal + OpenSSH for SSH connections to Linux systems, you lose the automatic X11 forwarding configuration that PuTTY provides with VcXsrv. This solution automatically detects your Windows IP and configures the DISPLAY environment variable, eliminating the need to manually set `DISPLAY=windows_ip:10` every time you connect.

## ✨ Features

- 🔍 **Automatic IP Detection** - Detects Windows client IP from SSH connection
- 🔄 **Auto-Configuration** - Sets DISPLAY variable automatically on login
- 🧪 **Connection Testing** - Built-in tools to test X11 connectivity
- 🛡️ **Multiple Display Support** - Tests common VcXsrv display numbers (:0, :10, :20)
- 📊 **Diagnostics** - Comprehensive troubleshooting and debugging tools
- 🎯 **Cross-Platform** - Works with any Linux distribution (Ubuntu, Debian, etc.)

## 📋 Prerequisites

### On Windows:
- [VcXsrv Windows X Server](https://sourceforge.net/projects/vcxsrv/)
- Windows Terminal
- OpenSSH Client (built into Windows 10/11)
- PowerShell

### On Ubuntu/Linux:
- OpenSSH Server
- `xauth` and `x11-apps` packages
- Bash shell

## 🛠️ Installation

### Step 1: Windows Setup

1. **Install VcXsrv:**
   - Download and install VcXsrv from [SourceForge](https://sourceforge.net/projects/vcxsrv/)
   - Configure it to use display `:10` (or your preferred number)
   - Enable access control if needed

2. **Run the PowerShell Setup Script:**
   ```powershell
   # Copy the windows-ssh-setup.ps1 to your Windows machine
   # Right-click and "Run with PowerShell" or run in PowerShell:
   .\windows-ssh-setup.ps1
   ```

### Step 2: Ubuntu Setup

1. **Copy the setup files:**
   ```bash
   # Copy these files to your Ubuntu home directory:
   # - x11-auto-display.sh
   # - x11-connection-test.sh
   # - ssh-config-snippet
   ```

2. **Update SSH configuration:**
   ```bash
   # Add the SSH config snippet to ~/.ssh/config
   cat ssh-config-snippet >> ~/.ssh/config
   ```

3. **Update bash configuration:**
   ```bash
   # Add the X11 configuration to ~/.bashrc
   # The auto-display script will automatically source on login
   ```

4. **Install required packages:**
   ```bash
   sudo apt update
   sudo apt install xauth x11-apps
   ```

## 🚀 Usage

### Connect with X11 Forwarding:
```bash
ssh -X username@ubuntu-server
```

### Test X11 Connection:
```bash
# Run the comprehensive test
./x11-connection-test.sh

# Or use the quick test function
x11-test
```

### Launch GUI Applications:
```bash
# Any X11 application will now work automatically
xclock &
xeyes &
gedit filename.txt
firefox &
```

### Manual Configuration (if needed):
```bash
# Set DISPLAY manually
set_x11_display

# View X11 information
x11-info
```

## 📁 File Structure

```
├── README.md                           # This file
├── windows-ssh-setup.ps1              # Windows PowerShell setup script
├── x11-auto-display.sh               # Ubuntu automatic DISPLAY detection
├── x11-connection-test.sh           # X11 connectivity test script
├── ssh-config-snippet               # SSH client configuration
├── bashrc-snippet                   # Bash configuration snippet
├── docs/
│   ├── troubleshooting.md           # Troubleshooting guide
│   ├── vcxsrv-setup.md            # VcXsrv configuration guide
│   └── ssh-config-examples.md     # SSH configuration examples
└── examples/
    ├── automatic-demo.sh          # Demo of automatic configuration
    └── manual-setup-example.sh    # Manual setup example
```

## 🔧 Configuration Options

### SSH Client Configuration
```ssh_config
Host *
    ForwardX11 yes
    ForwardX11Trusted yes
    ForwardX11Timeout 596h
    RemoteForward localhost:6000 localhost:6000
    SendEnv DISPLAY
```

### VcXsrv Configuration
- **Display Number**: `:10` (default in scripts)
- **Access Control**: Disabled or configured for your network
- **Window Mode**: Multi-window or Large Desktop
- **Client Startup**: Start no client

### Environment Variables
- `DISPLAY`: Automatically set to `windows_ip:10.0`
- `XAUTHORITY`: Points to `~/.Xauthority`
- `SSH_CONNECTION`: Used to detect client IP

## 🧪 Testing and Troubleshooting

### Common Issues:

1. **Cannot connect to X server:**
   ```bash
   # Check VcXsrv is running
   x11-info

   # Test different display numbers
   export DISPLAY=192.168.1.x:0.0
   xclock
   ```

2. **Authentication errors:**
   ```bash
   # Check XAUTHORITY
   echo $XAUTHORITY

   # Generate new authority
   xauth generate $DISPLAY .
   ```

3. **Firewall issues:**
   - Allow port 6000 (or your display port + 6000) in Windows Firewall
   - Check VcXsrv access control settings

### Debug Commands:
```bash
# Full connectivity test
./x11-connection-test.sh

# Check SSH forwarding
ssh -X -v username@server

# Test X server directly
xdpyinfo -display $DISPLAY
```

## 🎯 Advanced Usage

### Multiple VcXsrv Instances:
If you run multiple VcXsrv instances with different display numbers, the script will automatically detect the working one.

### Network Configurations:
- **Local Network**: Works with 192.168.x.x, 10.x.x.x, 172.x.x.x ranges
- **VPN**: Should work with most VPN configurations
- **Remote**: May require additional firewall and security configuration

### Custom Display Numbers:
Modify the `DISPLAY_NUMBERS` array in `x11-auto-display.sh`:
```bash
DISPLAY_NUMBERS=(0 10 20 30 40)  # Add your custom display numbers
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Test your changes
4. Submit a pull request

## 📄 License

MIT License - feel free to use and modify for your needs.

## 🙏 Acknowledgments

- [VcXsrv](https://sourceforge.net/projects/vcxsrv/) - Windows X Server
- [OpenSSH](https://www.openssh.com/) - Secure Shell protocol
- [Windows Terminal](https://github.com/microsoft/terminal) - Modern terminal emulator

## 📞 Support

If you encounter issues:
1. Run the diagnostic script: `./x11-connection-test.sh`
2. Check the troubleshooting guide in `docs/troubleshooting.md`
3. Open an issue with your system information and error messages

---

**Note**: This solution was developed to replace PuTTY's X11 forwarding convenience when using Windows Terminal + OpenSSH with VcXsrv on Ubuntu/WSL systems.