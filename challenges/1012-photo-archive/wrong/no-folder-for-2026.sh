find ~/cards -type f -iname '2026*.jpg' ! -path '*/previews/*' -print0 | while IFS= read -r -d '' p; do mv "$p" ~/archive/2026; done
