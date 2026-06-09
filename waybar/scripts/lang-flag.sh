#!/bin/bash
# Get current FCitx5 input method name
current=$(fcitx5-remote -n 2>/dev/null)

case "$current" in
    keyboard-br|keyboard-pt*|keyboard-pt_BR*)
        echo '{"text": "🇧🇷", "tooltip": "Português (Brasil)", "class": "pt-br"}'
        ;;
    pinyin|shuangpin|wubi*|cangjie*)
        echo '{"text": "🇨🇳", "tooltip": "简体中文 (Pinyin)", "class": "zh-cn"}'
        ;;
    *)
        # Fallback — still always shows something
        echo '{"text": "🌐", "tooltip": "'"$current"'", "class": "unknown"}'
        ;;
esac
