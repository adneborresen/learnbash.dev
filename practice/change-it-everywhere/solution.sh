find ~/site -name '*.conf' ! -path '*/backup/*' -exec sed -i 's/\bshop\.example\b/harbour-goods.example/g' {} +
grep -rn --include='*.conf' harbour-goods ~/site
