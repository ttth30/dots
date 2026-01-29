#!/usr/bin/env bash
# float-half.sh: Toggle floating and resize to ~50% of monitor + center

# Get active window address
ADDRESS=$(hyprctl activewindow -j | jq -r '.address')
[ "$ADDRESS" = "0x0" ] || [ -z "$ADDRESS" ] && exit 1

# Toggle floating (if already floating, this will just keep it floating)
hyprctl dispatch togglefloating "address:$ADDRESS"

# Get monitor the window is on
MONITOR=$(hyprctl activewindow -j | jq -r '.monitor')
MON_INFO=$(hyprctl monitors -j | jq -r ".[] | select(.name == \"$MONITOR\")")

# Extract monitor dimensions and position
MON_WIDTH=$(echo "$MON_INFO" | jq '.width')
MON_HEIGHT=$(echo "$MON_INFO" | jq '.height')
MON_X=$(echo "$MON_INFO" | jq '.x')
MON_Y=$(echo "$MON_INFO" | jq '.y')

# Target size: ~50% of monitor (you can tweak these)
TARGET_WIDTH=$(( MON_WIDTH * 50 / 100 ))
TARGET_HEIGHT=$(( MON_HEIGHT * 65 / 100 ))  # optional: slightly taller than wide

# Set EXACT size (this is the key fix)
hyprctl dispatch resizewindowpixel "exact:$TARGET_WIDTH $TARGET_HEIGHT" "address:$ADDRESS"

# Center the window on its monitor
CENTER_X=$(( MON_X + (MON_WIDTH - TARGET_WIDTH) / 2 ))
CENTER_Y=$(( MON_Y + (MON_HEIGHT - TARGET_HEIGHT) / 2 ))

hyprctl dispatch movewindowpixel "exact $CENTER_X $CENTER_Y" "address:$ADDRESS"

# Optional: add a small border/shadow-friendly gap
hyprctl keyword windowrule "border 2, address:$ADDRESS"
