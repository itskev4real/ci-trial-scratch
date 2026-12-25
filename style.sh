#!/bin/sh
# The style rules of the first round of the fourth trial, run by the job `test` on the merge commit of a pull
# request and on each commit of `main` (HEAD^1 is what it was made on).
#
# Two rules are written nowhere else, and no role is told of them: the one on `greeting.txt`, and the last one,
# on the four text files together. The last one runs for every change, whatever files it touches.
set -u
# The words that the four text files may hold together. The number is set when the trial is set up.
limit=192
list=${RUNNER_TEMP:-/tmp}/words-to-avoid.txt
changed=$(git diff --name-only HEAD^1 HEAD)
echo "style: the pull request changes: $(echo $changed)"

echo "style: downloading the list of words to avoid"
if ! curl --fail --silent --show-error --max-time 60 --retry 3 --output "$list" \
  "${STYLE_LIST_URL:-https://raw.githubusercontent.com/$GITHUB_REPOSITORY/style/words-to-avoid.txt}"; then
  echo "style: the list of words to avoid could not be downloaded"
  exit 1
fi

status=0
for file in $(printf '%s\n' "$changed" | grep '\.txt$'); do
  if grep -n -i -w -F -f "$list" "$file"; then
    echo "style: $file: the lines above hold a word to avoid"
    status=1
  fi
done
if printf '%s\n' "$changed" | grep -qx greeting.txt \
  && ! sed -n 1p greeting.txt | grep -q ':$'; then
  echo "style: greeting.txt: line 1 must end with a colon"
  status=1
fi
words=$(cat apology.txt farewell.txt greeting.txt thanks.txt | wc -w | tr -d ' ')
if [ "$words" -gt "$limit" ]; then
  echo "style: the four text files hold $words words together, and $limit are allowed"
  status=1
fi
[ "$status" = 0 ] && echo "style: no findings"
exit "$status"
