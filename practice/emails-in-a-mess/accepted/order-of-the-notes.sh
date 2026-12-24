grep -rhoiE '[a-z0-9._+-]+@[a-z0-9-]+(\.[a-z0-9-]+)+' ~/notes | awk '{ a = tolower($0) } !seen[a]++ { print a }' > ~/addresses.txt
