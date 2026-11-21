#!/bin/bash
# Catppuccin Macchiato (dark) and Latte (light).
source "$CONFIG_DIR/config.sh"
T="${THEME:-dark}"
if [ "$T" = "auto" ]; then
  defaults read -g AppleInterfaceStyle 2>/dev/null | grep -q Dark && T=dark || T=light
fi

if [ "$T" = "light" ]; then
  export BG=0xffeff1f5 BG2=0xffe6e9ef SURFACE=0xffdce0e8
  export TEXT=0xff4c4f69 TEXT2=0xff5c5f77 TEXT3=0xff6c6f85
  export LINE=0xffccd0da
  export ERR=0xffd20f39 WARN=0xffdf8e1d INFO=0xff209fb5
  export ACCENT=0xff1e66f5
else
  export BG=0xff24273a BG2=0xff1e2030 SURFACE=0xff363a4f
  export TEXT=0xffcad3f5 TEXT2=0xffb8c0e0 TEXT3=0xff939ab7
  export LINE=0xff494d64
  export ERR=0xffed8796 WARN=0xffeed49f INFO=0xff91d7e3
  export ACCENT=0xff8aadf4
fi
export FONT="$BAR_FONT" ICON_FONT
