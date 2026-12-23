find ~/site -name '*.conf' ! -path '*/backup/*' -exec sed -i.bak 's/\bshop\.example\b/harbour-goods.example/g' {} +
