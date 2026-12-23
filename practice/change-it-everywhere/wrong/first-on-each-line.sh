find ~/site -name '*.conf' ! -path '*/backup/*' -exec sed -i 's/\bshop\.example\b/harbour-goods.example/' {} +
