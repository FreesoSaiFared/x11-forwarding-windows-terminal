#!/bin/bash

# X11 Connection Test Script
# Tests X11 forwarding connectivity from Ubuntu to Windows VcXsrv

echo "🔍 X11 Connection Test Script"
echo "================================"

# Check if we're in SSH session
if [ -z "$SSH_CONNECTION" ]; then
    echo "❌ Not in SSH session. This script is for remote X11 testing."
    exit 1
fi

# Extract client IP
CLIENT_IP=$(echo "$SSH_CONNECTION" | awk '{print $1}')
echo "📡 Connected from: $CLIENT_IP"

# Check current DISPLAY
echo "🖥️  Current DISPLAY: ${DISPLAY:-not set}"

# Test X11 connectivity
test_x11_connection() {
    local test_display="$1"
    echo ""
    echo "🧪 Testing X11 connection to: $test_display"

    # Test if we can connect
    if timeout 5 xwininfo -display "$test_display" -root >/dev/null 2>&1; then
        echo "✅ SUCCESS: X11 connection established!"

        # Test actual X11 app
        if timeout 3 xclock -display "$test_display" >/dev/null 2>&1; then
            echo "✅ SUCCESS: X11 apps can launch!"

            # Launch test apps
            echo "🚀 Launching test applications..."
            xclock -display "$test_display" &
            xeyes -display "$test_display" &

            echo "✨ Test apps launched. Check your Windows desktop!"
            return 0
        else
            echo "⚠️  WARNING: Can connect but apps may not work"
            return 1
        fi
    else
        echo "❌ FAILED: Cannot connect to X server at $test_display"
        return 1
    fi
}

# Test common display numbers
echo ""
echo "🔍 Testing common VcXsrv display configurations..."

COMMON_DISPLAYS=(
    "$CLIENT_IP:0.0"
    "$CLIENT_IP:10.0"
    "$CLIENT_IP:20.0"
    "localhost:10.0"
    ":10.0"
)

SUCCESS=false
for DISPLAY_TEST in "${COMMON_DISPLAYS[@]}"; do
    if test_x11_connection "$DISPLAY_TEST"; then
        SUCCESS=true
        export DISPLAY="$DISPLAY_TEST"
        echo ""
        echo "💡 DISPLAY automatically set to: $DISPLAY"
        echo "💡 To make this permanent, add this to your ~/.bashrc:"
        echo "   export DISPLAY=\"$DISPLAY_TEST\""
        break
    fi
done

if [ "$SUCCESS" = false ]; then
    echo ""
    echo "❌ No working X11 connection found!"
    echo ""
    echo "🔧 Troubleshooting steps:"
    echo "1. Ensure VcXsrv is running on Windows"
    echo "2. Check VcXsrv configuration (display number, access control)"
    echo "3. Verify Windows Firewall allows X11 connections"
    echo "4. Try manual DISPLAY setting:"
    echo "   export DISPLAY=\"$CLIENT_IP:10.0\""
    echo "5. Test with: xclock"
fi

echo ""
echo "📋 X11 Information:"
echo "   Client IP: $CLIENT_IP"
echo "   SSH Connection: $SSH_CONNECTION"
echo "   XAUTHORITY: ${XAUTHORITY:-$HOME/.Xauthority}"