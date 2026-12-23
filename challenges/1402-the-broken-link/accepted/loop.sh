find ~/website -xtype l | while read -r link; do ln -sf "$(find ~/studio -name "$(basename "$(readlink "$link")")")" "$link"; done
