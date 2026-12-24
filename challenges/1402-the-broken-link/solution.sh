find ~/website/pictures -xtype l
cd ~/website/pictures
readlink front-4.jpg sale-2.jpg newsletter/left.jpg
find ~/studio -name wool-blanket.jpg -o -name teapot-green.jpg -o -name lantern.jpg
ln -sf ~/studio/textiles/wool-blanket.jpg front-4.jpg
ln -sf ~/studio/tableware/teapot-green.jpg sale-2.jpg
ln -sf ~/studio/lamps/lantern.jpg newsletter/left.jpg
find ~/website/pictures -xtype l
