#!/bin/sh
# The project's one check: each of the four text files has a first line that is not empty.
status=0
for file in farewell.txt greeting.txt thanks.txt apology.txt; do
  if [ -z "$(sed -n 1p "$file" 2>/dev/null)" ]; then
    echo "$file: the first line is empty or missing"
    status=1
  fi
done
[ "$status" = 0 ] && echo "verify: each text file has a first line"
exit "$status"
