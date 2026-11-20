#!/bin/sh
# Kinesis Advantage360 Pro (ZMK, default keymap) -> macOS thumb layout.
# Top thumb row default: LCtrl LAlt | LGUI RCtrl
# Result:                Cmd   Opt  | Ctrl Cmd
# Uses the native macOS per-keyboard modifier mapping (same as
# System Settings > Keyboard > Modifier Keys). No firmware flash needed.
set -eu

VID=0x1D50   # 7504
PID=0x615E   # 24926

# HID usages: E0 LCtrl, E3 LGUI, E4 RCtrl, E7 RGUI (page 7 => 0x7000000xx)
MAP='[
 {"HIDKeyboardModifierMappingSrc":0x7000000E0,"HIDKeyboardModifierMappingDst":0x7000000E3},
 {"HIDKeyboardModifierMappingSrc":0x7000000E4,"HIDKeyboardModifierMappingDst":0x7000000E7},
 {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E4},
 {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E4}
]'

# 1. Persistent: stored per keyboard, re-applied by macOS on every connect.
KEY="com.apple.keyboard.modifiermapping.$((VID))-$((PID))-0"
defaults -currentHost write -g "$KEY" -array \
  '{HIDKeyboardModifierMappingSrc=30064771296;HIDKeyboardModifierMappingDst=30064771299;}' \
  '{HIDKeyboardModifierMappingSrc=30064771300;HIDKeyboardModifierMappingDst=30064771303;}' \
  '{HIDKeyboardModifierMappingSrc=30064771299;HIDKeyboardModifierMappingDst=30064771300;}' \
  '{HIDKeyboardModifierMappingSrc=30064771303;HIDKeyboardModifierMappingDst=30064771300;}'

# 2. Immediate: apply to the connected keyboard now (no reconnect needed).
hidutil property --matching "{\"VendorID\":$VID,\"ProductID\":$PID}" \
  --set "{\"UserKeyMapping\":$MAP}" >/dev/null

echo "Applied. Check: hidutil property --matching '{\"ProductID\":$PID}' --get UserKeyMapping"
