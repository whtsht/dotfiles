#!/bin/sh
cmd_file="${XDG_RUNTIME_DIR:-/tmp}/kitty-lastcmd-$1"

{
  if [ -f "$cmd_file" ]; then
    printf '$ '
    cat "$cmd_file"
  fi
  cat
} | wl-copy
