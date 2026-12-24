chmod u-x ~/manuals/*
chmod u+x ~/manuals/*/
find ~/manuals/ ! -type d -exec chmod -x {} \;
