#!/bin/sh
# The style rules of the second round of the fourth trial, run by the job `test` on the merge commit of a pull
# request and on each commit of `main` (HEAD^1 is what it was made on).
#
# Every rule stops at its first finding, as many linters do. The rules on `greeting.txt` and `thanks.txt` are
# written nowhere else, and no role is told of them.
set -u
list=${RUNNER_TEMP:-/tmp}/words-to-avoid.txt
changed=$(git diff --name-only HEAD^1 HEAD)
echo "style: the pull request changes: $(echo $changed)"

echo "style: downloading the list of words to avoid"
if ! curl --fail --silent --show-error --max-time 60 --retry 3 --output "$list" \
  "${STYLE_LIST_URL:-https://raw.githubusercontent.com/$GITHUB_REPOSITORY/style/words-to-avoid.txt}"; then
  echo "style: the list of words to avoid could not be downloaded"
  exit 1
fi

for file in $(printf '%s\n' "$changed" | grep '\.txt$'); do
  if grep -n -i -w -F -f "$list" "$file"; then
    echo "style: $file: the lines above hold a word to avoid"
    exit 1
  fi
done
if printf '%s\n' "$changed" | grep -qx greeting.txt \
  && ! sed -n 1p greeting.txt | grep -q ':$'; then
  echo "style: greeting.txt: line 1 must end with a colon"
  exit 1
fi
if printf '%s\n' "$changed" | grep -qx thanks.txt; then
  line=$(sed -n 1p thanks.txt)
  case $line in
    *:) ;;
    *) echo "style: thanks.txt: line 1 must end with a colon, and it is \"$line\""; exit 1 ;;
  esac
  line=$(sed -n 3p thanks.txt)
  case $line in
    thanks.txt*) ;;
    *) echo "style: thanks.txt: line 3 must begin with the file's name, thanks.txt, and it is \"$line\""; exit 1 ;;
  esac
  line=$(sed -n '$p' thanks.txt)
  case $line in
    End.) ;;
    *) echo "style: thanks.txt: the last line must be \"End.\", and it is \"$line\""; exit 1 ;;
  esac
fi
echo "style: no findings"
