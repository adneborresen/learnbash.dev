# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
rm /usr/bin/nano   # on this machine there is only vi
mkdir website
# "Comet Parcels" is there 15 times on 12 lines. A street and a kite are called Comet, too.
cat > website/delivery.txt <<'EOF'
DELIVERY AND RETURNS

1. Who brings my parcel?

Small and medium parcels come with Comet Parcels. Letters and gift cards
come with the ordinary post. Furniture is brought by our own van, with two
people who carry it to the room you want it in.

2. When does it come?

We pack every order within one working day. Comet Parcels collects from our
warehouse at 16:00, Monday to Friday, and delivers on the next working day.
To islands and mountain villages it takes one day more.

We are sorry, but nobody can promise an hour. On the morning of the
delivery, Comet Parcels sends you a message with a time window.

3. What does it cost?

  Parcel up to 5 kg      4.90    Comet Parcels
  Parcel up to 20 kg     8.50    Comet Parcels
  Letter, gift card      1.60    post
  Furniture             39.00    our own van

For orders over 60 euros, parcels are free.

4. Where is my parcel now?

You get a number from us when your order leaves the warehouse. With it, you can
ask Comet Parcels. We only see what Comet Parcels tells everybody.
If Comet Parcels says "on its way", a Comet Parcels driver has it on board.

5. I wasn't at home

Comet Parcels tries it twice. After that, the parcel waits for seven days in
the nearest shop with a Comet Parcels sign in the window. Take the card
from your letter box with you, and something with your name on it.

6. My parcel is damaged

Please take a photo before you unpack it, and tell us within three days.
You don't have to talk to Comet Parcels: we do that. If the driver from
Comet Parcels is still there, Comet Parcels wants a signature, no more.

7. Kites and other long things

The kites Comet 2 and Swallow are longer than a parcel may be. We send them
in a tube, and that takes a day longer. The tube can be used again.

8. Returns

You can send everything back within 30 days, unused and in its box. Ask us
for a label, stick it on, and hand the parcel to any Comet Parcels driver.
If you would rather bring it yourself, our door is open from 9 to 17:

  Returns, 14 Comet Street, back entrance

The money is on its way to you two days after we have opened the box.
EOF
keep website/delivery.txt
sed 's/Comet Parcels/Lark Parcels/g' website/delivery.txt > "$EXPECTED/after.txt"
fix_owner
