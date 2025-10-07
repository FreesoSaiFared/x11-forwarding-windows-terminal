#!/bin/bash

# Automatic X11 DISPLAY Configuration
# This script automatically detects and sets the DISPLAY variable
# for X11 forwarding when connecting from Windows Terminal + VcXsrv

set_x11_display() {
    # Check if we're in an SSH session
    if [ -n "$SSH_CONNECTION" ]; then
        # Extract client IP from SSH_CONNECTION
        # Format: "client_ip client_port server_ip server_port"
        CLIENT_IP=$(echo "$SSH_CONNECTION" | awk '{print $1}')

        # Check if client IP looks like a Windows machine
        if [[ "$CLIENT_IP" =~ ^192\.168\. ]] || [[ "$CLIENT_IP" =~ ^10\. ]] || [[ "$CLIENT_IP" =~ ^172\. ]] || [[ "$CLIENT_IP" =~ ^127\. ]]; then
            # Try different X11 display numbers (VcXsrv typically uses :0, :10, etc.)
            DISPLAY_NUMBERS=(0 10 20)

            for DISPLAY_NUM in "${DISPLAY_NUMBERS[@]}"; do
                TEST_DISPLAY="$CLIENT_IP:$DISPLAY_NUM.0"

                # Test if we can connect to this X server
                if timeout 2 xwininfo -display "$TEST_DISPLAY" -root >/dev/null 2>&1; then
                    export DISPLAY="$TEST_DISPLAY"
                    echo "✓ X11 DISPLAY automatically set to: $DISPLAY"
                    return 0
                fi
            done

            # If no active X server found, set default display
            export DISPLAY="$CLIENT_IP:10.0"
            echo "⚠ X11 DISPLAY set to default: $DISPLAY"
            echo "Make sure VcXsrv is running on Windows with display :10"
        else
            # Fallback to local display
            export DISPLAY="${DISPLAY:-:10}"
            echo "✓ X11 DISPLAY set to: $DISPLAY"
        fi
    else
        # Local session - don't modify DISPLAY
        echo "ℹ Local session - DISPLAY unchanged: ${DISPLAY:-:0}"
    fi
}

# Auto-run when script is sourced
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    # Script is being executed directly
    set_x11_display
else
    # Script is being sourced
    echo "X11 display auto-configuration loaded. Use 'set_x11_display' to run manually."
fi