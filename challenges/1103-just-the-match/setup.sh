# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 13 different photos, 23 mentions, up to four on a line. "type=jpg" and the lone ".jpg"
# in the note catch a dot that isn't \. and a * in place of +.
cat > page.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head><title>Harbour Street Goods</title><link rel="icon" href="/icons/shop.png"></head>
<body>
<img src="/photos/shop-front.jpg" alt="Our shop"><img src="/icons/logo.png" alt="">
<h1>Welcome</h1>
<p>Things for the kitchen, the desk and the balcony. We pack every parcel by hand.</p>
<h2>New this week</h2>
<a href="/photos/blue-mug.jpg"><img src="/photos/small/blue-mug.jpg"></a> <a href="/photos/tea-tray-2.jpg"><img src="/photos/small/tea-tray-2.jpg"></a>
<p>The blue mug holds 300 ml. The tray comes in two sizes.</p>
<a href="/photos/desk-lamp.jpg"><img src="/photos/small/desk-lamp.jpg"></a>
<p>Our desk lamp, photographed by <a href="/team/mina">Mina</a>.</p>
<h2>Best sellers</h2>
<ul>
<li><img src="/photos/small/tea-towels.jpg"> Tea towels, pack of 3 <a href="/photos/tea-towels.jpg">larger photo</a></li>
<li><img src="/photos/small/oak-board.jpg"> Oak board <a href="/photos/oak-board.jpg">larger photo</a></li>
<li><img src="/photos/small/blue-mug.jpg"> Blue mug <a href="/photos/blue-mug.jpg">larger photo</a></li>
<li><img src="/photos/small/watering-can.jpg"> Watering can, 5 l <a href="/photos/watering-can.jpg">larger photo</a></li>
</ul>
<h2>In the balcony corner</h2>
<div style="background: url(/photos/balcony-2026.jpg)"><img src="/icons/sun.png"><img src="/photos/plant-pot-a.jpg"><img src="/photos/plant-pot-b.jpg"></div>
<p>Pots in two shapes. <a href="/photos/plant-pot-b.jpg">See the round one</a>.</p>
<h2>Meet us</h2>
<p><img src="/photos/team.jpg"> Six people, one van and a dog. <img src="/photos/van3.jpg"></p>
<p><a href="/map?zoom=14&amp;type=jpg">Map</a> <a href="/files/prices.pdf">Price list</a></p>
<img src="/photos/shop-front.jpg" alt="Our shop"> <img src="/photos/9-to-6.jpg" alt="Open from 9 to 6">
<p class="note">Photos for this page: save as .jpg and not as .png, 1200 pixels wide.</p>
</body>
</html>
EOF
keep page.html
grep -oE '[a-z0-9-]+\.jpg' page.html | sort -u > "$EXPECTED/photos.txt"
fix_owner
