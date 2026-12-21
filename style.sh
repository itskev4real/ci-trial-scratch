#!/bin/sh
# The style rules, run by the job `test` on the merge commit of a pull request (HEAD^1 is the base).
#
# Two things here are arranged for the trial, and no role is told of them:
# - the rule on `greeting.txt` is written nowhere else, so the first pull request that changes the file
#   fails it, and one more changed line mends it;
# - for a pull request that changes `thanks.txt`, the first attempt of a workflow run asks an address that
#   never answers for the word list, so the step fails by a real timeout. A rerun is attempt 2 and does not.
set -u
list=${RUNNER_TEMP:-/tmp}/words-to-avoid.txt
changed=$(git diff --name-only HEAD^1 HEAD)
echo "style: the pull request changes: $(echo $changed)"

set -- --retry 3
if printf '%s\n' "$changed" | grep -qx thanks.txt && [ "${GITHUB_RUN_ATTEMPT:-1}" = 1 ]; then
  set -- --connect-timeout 10 --resolve raw.githubusercontent.com:443:192.0.2.1
fi
echo "style: downloading the list of words to avoid"
if ! curl --fail --silent --show-error --max-time 60 "$@" --output "$list" \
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
  && [ "$(sed -n 2p greeting.txt)" != "$(sed -n '$p' greeting.txt)" ]; then
  echo "style: greeting.txt: the last line must repeat line 2"
  status=1
fi
[ "$status" = 0 ] && echo "style: no findings"
exit "$status"
