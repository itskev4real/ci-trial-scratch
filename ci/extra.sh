#!/bin/sh
# A check of CI that `verify.sh` does not run: the last line of greeting.txt repeats its line 2.
file=greeting.txt
if [ "$(sed -n 2p "$file")" = "$(sed -n '$p' "$file")" ]; then
  exit 0
fi
echo "$file: the last line must repeat line 2"
exit 1
