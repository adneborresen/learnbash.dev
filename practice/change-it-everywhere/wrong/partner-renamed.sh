find ~/site -name '*.conf' ! -path '*/backup/*' -exec sed -i 's/shop\.example/harbour-goods.example/g' {} +
