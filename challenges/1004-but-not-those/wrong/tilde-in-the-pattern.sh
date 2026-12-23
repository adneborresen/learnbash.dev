# shellcheck disable=SC2088
find ~/texts -type f ! -name '*-draft.txt' ! -path '~/texts/*/archive/*' > ~/to-translate.txt
