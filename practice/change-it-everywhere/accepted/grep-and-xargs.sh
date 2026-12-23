grep -rlZ --include='*.conf' --exclude-dir=backup '\bshop\.example\b' ~/site | xargs -0 sed -i 's/\bshop\.example\b/harbour-goods.example/g'
