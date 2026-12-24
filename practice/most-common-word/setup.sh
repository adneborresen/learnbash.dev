# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# kettle 18, a 16, the 15. "the" wins if capitals count as other letters, "a" if the punctuation
# stays on the words.
cat > reviews.txt <<'EOF'
Lovely kettle. It boils fast, and the handle stays cool.
Kettle arrived with a dent in the lid, but the shop sent a new one next day.
This mug is bigger than I thought. My tea is cold before I reach the end.
KETTLE STOPPED WORKING AFTER A WEEK!
I bought this kettle for my mother. She says it's her best kettle since 1974.
Two mugs, one kettle, no complaints.
"Good kettle," says my husband, and he has never liked a kettle before.
My mug isn't the colour in the picture. It's nice, though.
Kettle: five stars. Delivery: three stars.
Great mug; its glaze is smooth and its handle fits a whole hand.
Is it a kettle? Is it a work of art? It is both.
A fine tray. Mug on tray: better. All biscuits were gone at once.
My kettle, my rules. This one whistles when I ask it to.
Don't put the lid in the dishwasher. The kettle itself is easy to clean.
We have used it every day since May - not one drop of limescale on the element.
Kettle and mug came in one box. Clever, and no plastic.
A kettle that pours without dripping. Finally!
One mug had a chip. The shop answered the same evening and I got a new mug.
Small kettle, big smile.
Heavy, but it's a (very) good heavy. Feels like it will last.
Kettle, tea, sofa. That is my whole review.
A warm blanket, and a lovely colour.
What a KETTLE! It even looks good next to the old stove.
I wanted green and got blue. Kept it, because blue is better.
Kettle too small for a big family: one litre, and then you wait again.
Looks like the photo, boils like the best of them.
EOF
fix_owner
