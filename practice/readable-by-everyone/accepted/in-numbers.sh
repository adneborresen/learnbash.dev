find ~/servers -name '*.key' ! -type d -perm /004 -print0 | xargs -0 chmod u=rw,go=
