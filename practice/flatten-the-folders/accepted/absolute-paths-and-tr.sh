find ~/camera -type f \( -name '*.jpg' -o -name '*.JPG' \) -print0 | while IFS= read -r -d '' photo; do name=${photo#"$HOME/camera/"}; cp "$photo" "$HOME/album/$(tr / - <<< "$name")"; done
