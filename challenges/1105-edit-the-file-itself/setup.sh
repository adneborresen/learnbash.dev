# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# "over 50 EUR" is there 12 times on 11 lines. Other amounts must stay.
mkdir website
cat > website/texts.txt <<'EOF'
# Texts of the website. One line for each: name = text
top.banner = Free delivery for orders over 50 EUR
top.greeting = Welcome to our shop
top.sale = Winter sale until 31 January
basket.empty = Your basket is empty
basket.hint = Orders over 50 EUR are delivered free of charge
basket.missing = You are nearly there: delivery is free over 50 EUR
basket.free = Your order is over 50 EUR. Delivery is free.
basket.voucher = Vouchers of up to 50 EUR can be used here
basket.insured = Parcels over 150 EUR are insured
delivery.title = Delivery and costs
delivery.price = We charge 4.90 EUR, and nothing for orders over 50 EUR
delivery.abroad = Outside the country: 12.50 EUR, free for orders over 150 EUR
delivery.table = up to 50 EUR: 4.90 EUR, over 50 EUR: free
delivery.time = 2 to 5 days
delivery.express = Express costs 9.50 EUR, also for orders over 50 EUR
delivery.furniture = Furniture over 50 kg is delivered to your front door
delivery.example = Two orders over 50 EUR? Both are free. One over 50 EUR and one below? You pay once.
returns.title = Returns
returns.free = Returns are free within 30 days
returns.large = For returns over 500 EUR, please phone us first
gift.title = Gift cards
gift.amounts = Gift cards of 10, 25, 50 and 100 EUR
gift.limit = We send gift cards of up to 50 EUR by mail, larger ones by post
gift.wrap = Gift wrapping: 2.50 EUR
business.title = For companies
business.discount = Orders over 500 EUR: 5 percent discount
business.delivery = Companies, too, get free delivery over 50 EUR
business.invoice = Invoice for orders over 150 EUR
help.title = Questions?
help.phone = Call us from 9 to 17:50
help.costs = "What does delivery cost?" Nothing, if your order is over 50 EUR.
help.voucher = "Can I use two vouchers?" Yes, up to 50 EUR in total
foot.address = 50 Harbour Street
foot.delivery = Free delivery over 50 EUR
foot.note = All prices in EUR, with VAT
EOF
keep website/texts.txt
sed 's/over 50 EUR/over 60 EUR/g' website/texts.txt > "$EXPECTED/new.txt"
fix_owner
