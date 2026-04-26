#!/bin/bash

for cmd in slurp grim tesseract wl-copy notify-send; do
    if ! command -v $cmd &> /dev/null; then
        notify-send "OCR Error" "Missing required tool: $cmd" -u critical
        exit 1
    fi
done

SELECTION=$(slurp 2>/dev/null)
[[ -z "$SELECTION" ]] && exit 0

TEMP_FILE=$(mktemp /tmp/ocr-XXXXXX.png)
grim -g "$SELECTION" "$TEMP_FILE" || exit 1

TEXT=$(tesseract "$TEMP_FILE" - -l spa 2>/dev/null)
rm "$TEMP_FILE"

if [[ -n "$TEXT" ]]; then
    echo -n "$TEXT" | wl-copy

#shit it to the clipboard
    notify-send "OCR Success" "Text copied to clipboard" -t 3000
else
    notify-send "OCR Error" "No text found in selection" -u normal
fi
