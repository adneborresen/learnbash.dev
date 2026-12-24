find ~/share -type f -size +1024k ! -newermt '30 days ago' -print0 | xargs -0 ls -lS | awk '{ size = $5; sub(/^.* \//, "/"); print size, $0 }' > ~/clean-up.txt
