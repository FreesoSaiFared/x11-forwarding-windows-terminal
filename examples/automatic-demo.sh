#!/bin/bash

# X11 Forwarding Automatic Demo Script
# This script demonstrates the automatic X11 forwarding setup

echo "🚀 X11 Forwarding Automatic Demo"
echo "=================================="

# Check if we're in SSH session
if [ -z "$SSH_CONNECTION" ]; then
    echo "❌ This demo must be run from an SSH session"
    echo "Connect with: ssh -X username@hostname"
    exit 1
fi

# Extract connection info
CLIENT_IP=$(echo "$SSH_CONNECTION" | awk '{print $1}')
SERVER_IP=$(echo "$SSH_CONNECTION" | awk '{print $3}')
echo "📡 Connection Info:"
echo "   Client IP: $CLIENT_IP"
echo "   Server IP: $SERVER_IP"
echo "   SSH Connection: $SSH_CONNECTION"

# Check current X11 setup
echo ""
echo "🔍 Current X11 Setup:"
echo "   DISPLAY: ${DISPLAY:-not set}"
echo "   XAUTHORITY: ${XAUTHORITY:-not set}"

# Test X11 connectivity
test_x11() {
    local test_display="$1"
    echo ""
    echo "🧪 Testing X11 connection to: $test_display"

    if timeout 3 xwininfo -display "$test_display" -root >/dev/null 2>&1; then
        echo "✅ SUCCESS: X11 connection established!"
        return 0
    else
        echo "❌ FAILED: Cannot connect to X server"
        return 1
    fi
}

# Auto-detection demonstration
echo ""
echo "🤖 Auto-Detection Demo:"

# Test common display numbers
COMMON_DISPLAYS=(
    "$CLIENT_IP:0.0"
    "$CLIENT_IP:10.0"
    "$CLIENT_IP:20.0"
    "localhost:10.0"
    ":10.0"
)

FOUND_DISPLAY=""
for DISPLAY_TEST in "${COMMON_DISPLAYS[@]}"; do
    echo "   Testing: $DISPLAY_TEST"
    if test_x11 "$DISPLAY_TEST"; then
        FOUND_DISPLAY="$DISPLAY_TEST"
        break
    fi
done

# Set DISPLAY if found
if [ -n "$FOUND_DISPLAY" ]; then
    export DISPLAY="$FOUND_DISPLAY"
    echo ""
    echo "✨ Auto-detected DISPLAY: $DISPLAY"
else
    echo ""
    echo "⚠️  No working display found, trying fallback..."
    export DISPLAY="$CLIENT_IP:10.0"
    echo "   Using fallback DISPLAY: $DISPLAY"
fi

# Test applications
echo ""
echo "🎯 Testing X11 Applications:"

# Function to test application
test_app() {
    local app_name="$1"
    local app_cmd="$2"

    echo "   Testing $app_name..."
    if timeout 5 $app_cmd >/dev/null 2>&1; then
        echo "   ✅ $app_name: SUCCESS"
        return 0
    else
        echo "   ❌ $app_name: FAILED"
        return 1
    fi
}

# Test basic X11 apps
APPS=(
    "xclock;xclock"
    "xeyes;xeyes"
    "xterm;xterm -T 'Test Terminal' -e 'echo X11 Forwarding Works!; sleep 3'"
)

for app_info in "${APPS[@]}"; do
    IFS=';' read -r app_name app_cmd <<< "$app_info"
    test_app "$app_name" "$app_cmd"
done

# Launch demo applications
echo ""
echo "🚀 Launching Demo Applications..."

# Launch applications in background
if timeout 2 xclock >/dev/null 2>&1; then
    xclock -geometry 100x100-0+0 &
    echo "   🕐 Clock launched (top-left)"
fi

if timeout 2 xeyes >/dev/null 2>&1; then
    xeyes -geometry 200x200-0+100 &
    echo "   👀 Eyes launched (left side)"
fi

if timeout 2 xcalc >/dev/null 2>&1; then
    xcalc -geometry 200x150-0+300 &
    echo "   🔢 Calculator launched (left side)"
fi

# Test more complex applications
echo ""
echo "🧪 Advanced Application Tests:"

# Test file browser if available
if command -v nautilus >/dev/null 2>&1; then
    echo "   Testing Nautilus file browser..."
    if timeout 3 nautilus --no-desktop ~/ >/dev/null 2>&1; then
        nautilus --no-desktop ~/ &
        echo "   ✅ Nautilus: Launching..."
    else
        echo "   ❌ Nautilus: Failed"
    fi
elif command -v thunar >/dev/null 2>&1; then
    echo "   Testing Thunar file browser..."
    if timeout 3 thunar ~/ >/dev/null 2>&1; then
        thunar ~/ &
        echo "   ✅ Thunar: Launching..."
    else
        echo "   ❌ Thunar: Failed"
    fi
fi

# Test text editor
if command -v gedit >/dev/null 2>&1; then
    echo "   Testing Gedit text editor..."
    if timeout 3 gedit --help >/dev/null 2>&1; then
        echo "   ✅ Gedit: Available (not launching to avoid window)"
    else
        echo "   ❌ Gedit: Failed"
    fi
elif command -v mousepad >/dev/null 2>&1; then
    echo "   Testing Mousepad text editor..."
    if timeout 3 mousepad --help >/dev/null 2>&1; then
        echo "   ✅ Mousepad: Available (not launching to avoid window)"
    else
        echo "   ❌ Mousepad: Failed"
    fi
fi

# System information
echo ""
echo "📊 System Information:"
echo "   Operating System: $(uname -s)"
echo "   Kernel Version: $(uname -r)"
echo "   Architecture: $(uname -m)"
echo "   Username: $(whoami)"
echo "   Home Directory: $HOME"

# Network information
echo ""
echo "🌐 Network Information:"
echo "   Client IP: $CLIENT_IP"
echo "   Server IP: $SERVER_IP"
echo "   SSH Connection: $SSH_CONNECTION"
echo "   Current DISPLAY: $DISPLAY"

# SSH configuration check
echo ""
echo "🔧 SSH Configuration:"
echo "   SSH Client Version: $(ssh -V 2>&1 | cut -d' ' -f1)"
echo "   X11 Forwarding Enabled: $(ssh -G localhost | grep -i forwardx11 || echo 'Unknown')"

# Display final status
echo ""
echo "📋 Demo Summary:"
if [ -n "$FOUND_DISPLAY" ]; then
    echo "   ✅ Auto-detection: Working"
    echo "   ✅ X11 Connection: Working"
    echo "   ✅ Applications: Tested"
else
    echo "   ⚠️  Auto-detection: Using fallback"
    echo "   ❌ X11 Connection: May not be working"
    echo "   ⚠️  Applications: Limited functionality"
fi

echo ""
echo "💡 Tips:"
echo "   1. Ensure VcXsrv is running on Windows"
echo "   2. Check Windows Firewall allows X11 connections"
echo "   3. Verify SSH server has X11 forwarding enabled"
echo "   4. Use 'ssh -X' for trusted X11 forwarding"

echo ""
echo "🎉 Demo Complete!"
echo "Check your Windows desktop for launched applications."

# Keep script running briefly to see results
sleep 3

# Kill background apps before exiting
echo ""
echo "🧹 Cleaning up demo applications..."
pkill -f "xclock|xeyes|xcalc|nautilus|thunar" 2>/dev/null || true
echo "✅ Cleanup complete."