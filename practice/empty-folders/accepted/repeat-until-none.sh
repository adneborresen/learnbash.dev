while [ -n "$(find ~/projects -type d -empty)" ]; do find ~/projects -type d -empty -exec rmdir {} +; done
