grep -rl --include='*.conf' --exclude-dir=backup 'shop\.example' ~/site | xargs sed -i 's/\bshop\.example\b/harbour-goods.example/g'
