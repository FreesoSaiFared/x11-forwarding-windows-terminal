#!/bin/bash

# Manual X11 Forwarding Setup Example
# This script shows how to manually configure X11 forwarding

echo "🔧 Manual X11 Forwarding Setup Example"
echo "======================================"

# Check if we're in SSH session
if [ -z "$SSH_CONNECTION" ]; then
    echo "❌ This script must be run from an SSH session"
    exit 1
fi

# Extract connection information
CLIENT_IP=$(echo "$SSH_CONNECTION" | awk '{print $1}')
echo "📡 Detected Client IP: $CLIENT_IP"

# Function to display colored output
print_status() {
    local status="$1"
    local message="$2"
    case "$status" in
        "info")
            echo "ℹ️  $message"
            ;;
        "success")
            echo "✅ $message"
            ;;
        "warning")
            echo "⚠️  $message"
            ;;
        "error")
            echo "❌ $message"
            ;;
        *)
            echo "📝 $message"
            ;;
    esac
}

# Step 1: Check prerequisites
print_status "info" "Step 1: Checking prerequisites..."

# Check for xauth
if command -v xauth >/dev/null 2>&1; then
    print_status "success" "xauth is installed"
else
    print_status "error" "xauth is not installed"
    print_status "info" "Install with: sudo apt install xauth"
fi

# Check for basic X11 apps
if command -v xclock >/dev/null 2>&1; then
    print_status "success" "X11 applications are available"
else
    print_status "error" "X11 applications are not installed"
    print_status "info" "Install with: sudo apt install x11-apps"
fi

# Step 2: Show current configuration
print_status "info" ""
print_status "info" "Step 2: Current configuration..."
print_status "info" "DISPLAY: ${DISPLAY:-not set}"
print_status "info" "XAUTHORITY: ${XAUTHORITY:-$HOME/.Xauthority}"
print_status "info" "SSH_CONNECTION: $SSH_CONNECTION"

# Step 3: Manual DISPLAY setup
print_status "info" ""
print_status "info" "Step 3: Manual DISPLAY configuration..."

# Ask user for display preference
echo ""
echo "Available display options:"
echo "1) $CLIENT_IP:0.0   (VcXsrv display :0)"
echo "2) $CLIENT_IP:10.0  (VcXsrv display :10) - RECOMMENDED"
echo "3) $CLIENT_IP:20.0  (VcXsrv display :20)"
echo "4) localhost:10.0   (Local X11 server)"
echo "5) Custom display"

read -p "Select display option (1-5): " display_choice

case "$display_choice" in
    1)
        DISPLAY_SETTING="$CLIENT_IP:0.0"
        ;;
    2)
        DISPLAY_SETTING="$CLIENT_IP:10.0"
        ;;
    3)
        DISPLAY_SETTING="$CLIENT_IP:20.0"
        ;;
    4)
        DISPLAY_SETTING="localhost:10.0"
        ;;
    5)
        read -p "Enter custom display (e.g., 192.168.1.100:10.0): " DISPLAY_SETTING
        ;;
    *)
        print_status "warning" "Invalid selection, using default"
        DISPLAY_SETTING="$CLIENT_IP:10.0"
        ;;
esac

# Set the DISPLAY variable
export DISPLAY="$DISPLAY_SETTING"
print_status "success" "DISPLAY set to: $DISPLAY"

# Step 4: Test the connection
print_status "info" ""
print_status "info" "Step 4: Testing X11 connection..."

if timeout 3 xwininfo -display "$DISPLAY" -root >/dev/null 2>&1; then
    print_status "success" "X11 connection successful!"
else
    print_status "error" "X11 connection failed!"
    print_status "info" "Troubleshooting steps:"
    print_status "info" "1. Ensure VcXsrv is running on Windows"
    print_status "info" "2. Check Windows Firewall settings"
    print_status "info" "3. Verify VcXsrv display number matches"
    print_status "info" "4. Try a different display number"
    print_status "error" "Continuing with setup, but X11 may not work"
fi

# Step 5: Generate X authority (if needed)
print_status "info" ""
print_status "info" "Step 5: Configuring X authority..."

# Check if we need to generate X authority
if ! xauth list "$DISPLAY" >/dev/null 2>&1; then
    print_status "info" "Generating X authority entry..."
    if xauth generate "$DISPLAY" . >/dev/null 2>&1; then
        print_status "success" "X authority entry created"
    else
        print_status "warning" "Failed to create X authority entry"
    fi
else
    print_status "success" "X authority entry already exists"
fi

# Show current X authority entries
print_status "info" "Current X authority entries:"
xauth list 2>/dev/null || print_status "warning" "No X authority entries found"

# Step 6: Test applications
print_status "info" ""
print_status "info" "Step 6: Testing X11 applications..."

# Function to test application
test_application() {
    local app_name="$1"
    local app_command="$2"

    print_status "info" "Testing $app_name..."
    if timeout 5 "$app_command" >/dev/null 2>&1; then
        print_status "success" "$app_name: SUCCESS"
        return 0
    else
        print_status "error" "$app_name: FAILED"
        return 1
    fi
}

# Test basic applications
test_application "xclock" "xclock"
test_application "xeyes" "xeyes"
test_application "xcalc" "xcalc"

# Step 7: Create permanent configuration
print_status "info" ""
print_status "info" "Step 7: Creating permanent configuration..."

# Create bash configuration snippet
BASH_CONFIG_FILE="$HOME/.bashrc.x11"
cat > "$BASH_CONFIG_FILE" << EOF
# X11 Forwarding Configuration - Manual Setup
export DISPLAY="$DISPLAY_SETTING"
export XAUTHORITY="$XAUTHORITY"

# X11 Helper Functions
x11-test() {
    if timeout 2 xwininfo -display "\$DISPLAY" -root >/dev/null 2>&1; then
        echo "✅ X11 connection working"
        xclock &
    else
        echo "❌ X11 connection failed"
        echo "   DISPLAY: \$DISPLAY"
        echo "   Check VcXsrv and network connectivity"
    fi
}

x11-info() {
    echo "🖥️  X11 Information:"
    echo "   DISPLAY: \${DISPLAY:-not set}"
    echo "   XAUTHORITY: \${XAUTHORITY:-not set}"
    echo "   SSH_CONNECTION: \${SSH_CONNECTION:-not set}"
}

# Quick test aliases
alias xclock-test='xclock &'
alias xeyes-test='xeyes &'
EOF

print_status "success" "Created $BASH_CONFIG_FILE"

# Ask if user wants to add to .bashrc
read -p "Add X11 configuration to ~/.bashrc? (y/N): " add_to_bashrc
if [[ "$add_to_bashrc" =~ ^[Yy]$ ]]; then
    if ! grep -q "source.*$BASH_CONFIG_FILE" "$HOME/.bashrc"; then
        echo "" >> "$HOME/.bashrc"
        echo "# X11 Forwarding Configuration" >> "$HOME/.bashrc"
        echo "source \"$BASH_CONFIG_FILE\"" >> "$HOME/.bashrc"
        print_status "success" "Added to ~/.bashrc"
    else
        print_status "info" "Already configured in ~/.bashrc"
    fi
fi

# Step 8: Create SSH configuration snippet
print_status "info" ""
print_status "info" "Step 8: Creating SSH configuration..."

SSH_CONFIG_DIR="$HOME/.ssh"
SSH_CONFIG_FILE="$SSH_CONFIG_DIR/config"

if [ ! -d "$SSH_CONFIG_DIR" ]; then
    mkdir -p "$SSH_CONFIG_DIR"
    chmod 700 "$SSH_CONFIG_DIR"
fi

SSH_SNIPPET_FILE="$SSH_CONFIG_DIR/config.x11"
cat > "$SSH_SNIPPET_FILE" << EOF
# X11 Forwarding SSH Configuration
Host *
    ForwardX11 yes
    ForwardX11Trusted yes
    ForwardX11Timeout 596h
    RemoteForward localhost:6000 localhost:6000
    SendEnv DISPLAY

# For this specific connection
Host x11-manual
    HostName $SERVER_IP
    User $(whoami)
    ForwardX11 yes
    ForwardX11Trusted yes
    SetEnv DISPLAY $DISPLAY_SETTING
EOF

print_status "success" "Created $SSH_SNIPPET_FILE"

# Ask if user wants to merge SSH config
read -p "Merge SSH configuration with ~/.ssh/config? (y/N): " merge_ssh
if [[ "$merge_ssh" =~ ^[Yy]$ ]]; then
    if [ -f "$SSH_CONFIG_FILE" ]; then
        # Backup existing config
        cp "$SSH_CONFIG_FILE" "$SSH_CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    fi

    # Create/append SSH config
    if [ -f "$SSH_CONFIG_FILE" ]; then
        if ! grep -q "Include.*config.x11" "$SSH_CONFIG_FILE"; then
            echo "" >> "$SSH_CONFIG_FILE"
            echo "Include config.x11" >> "$SSH_CONFIG_FILE"
        fi
    else
        cp "$SSH_SNIPPET_FILE" "$SSH_CONFIG_FILE"
    fi
    print_status "success" "SSH configuration updated"
fi

# Step 9: Launch test applications
print_status "info" ""
print_status "info" "Step 9: Launching test applications..."

read -p "Launch test applications? (y/N): " launch_apps
if [[ "$launch_apps" =~ ^[Yy]$ ]]; then
    print_status "info" "Launching applications..."

    # Launch applications with small delays
    if command -v xclock >/dev/null 2>&1; then
        xclock -geometry 100x100+50+50 &
        print_status "success" "Clock launched"
    fi

    sleep 1

    if command -v xeyes >/dev/null 2>&1; then
        xeyes -geometry 200x200+200+50 &
        print_status "success" "Eyes launched"
    fi

    sleep 1

    if command -v xcalc >/dev/null 2>&1; then
        xcalc -geometry 200x150+50+300 &
        print_status "success" "Calculator launched"
    fi

    print_status "info" "Check your Windows desktop for applications"
fi

# Step 10: Summary
print_status "info" ""
print_status "info" "Step 10: Setup Summary"

echo ""
echo "📋 Manual Setup Complete!"
echo ""
echo "Configuration Files Created:"
echo "  • $BASH_CONFIG_FILE"
echo "  • $SSH_SNIPPET_FILE"
echo ""
echo "Environment Variables Set:"
echo "  • DISPLAY=$DISPLAY_SETTING"
echo "  • XAUTHORITY=$XAUTHORITY"
echo ""
echo "Next Steps:"
echo "  1. Ensure VcXsrv is running with display ${DISPLAY_SETTING##*:}"
echo "  2. Test with: x11-test"
echo "  3. Start new SSH session for changes to take effect"
echo ""
echo "Troubleshooting Commands:"
echo "  • x11-info          - Show X11 information"
echo "  • xwininfo -root    - Test X11 connection"
echo "  • xclock            - Test basic X11 app"
echo ""
echo "💡 Tip: Use 'ssh -X username@hostname' for X11 forwarding"

# Final status
if timeout 2 xwininfo -display "$DISPLAY" -root >/dev/null 2>&1; then
    print_status "success" "🎉 Manual setup completed successfully!"
else
    print_status "warning" "⚠️  Setup completed, but X11 connection needs troubleshooting"
fi

echo ""
echo "📝 Configuration saved. You can now:"
echo "  • Source the bash config: source $BASH_CONFIG_FILE"
echo "  • Use SSH config: ssh -F $SSH_CONFIG_FILE x11-manual"
echo "  • Test X11: x11-test"