# The practice exercises

What is in `practice/`, one folder per id. They teach nothing new: each uses what the course teaches,
in a new situation. How to write one: [authoring.md](authoring.md#practice-exercises).

## Quick drills (`kind: drill`)

One small task that an experienced person does with one command line. The task shows the shape of the
result; the explanation shows the shortest good solution and one alternative.

| id | Title | Level | Topics | Task |
|---|---|---|---|---|
| newest-file | The newest file | Easy | files | Which file in a folder of 40 was changed last? (answer) |
| hidden-config | A hidden file | Easy | files | Copy the hidden settings file of an old home folder into the new one |
| folders-for-the-year | Folders for the year | Easy | files | `2027/01` … `2027/12`, each with `invoices` and `receipts` |
| only-the-pictures | Only the pictures | Easy | files, search | Move `.jpg`, `.JPG` and `.png` out of a mixed folder, other files stay |
| lines-in-total | Lines in total | Easy | text, pipes | How many lines do all `.csv` files together have, without the headers? (answer) |
| longest-line | The longest line | Medium | text, awk | Which line of a file is longest? Its number (answer) |
| middle-of-the-file | The middle of the file | Easy | text | Lines 120 to 140 into a new file |
| last-word | The last word | Easy | text, awk | The last column of lines with varying numbers of columns |
| most-common-word | The most common word | Medium | text, pipes | Ignoring case and punctuation (answer) |
| swap-the-columns | Swap the columns | Medium | text, awk, sed | `Last, First` becomes `First Last` |
| missing-number | The missing number | Medium | text, pipes | Which invoice number between the first and last is missing? (answer) |
| in-both-lists | In both lists | Easy | text, search | Customers who are in both of two unsorted lists |
| only-in-the-first | Only in the first | Easy | text | Lines of the first list that aren't in the second |
| no-blank-lines | No blank lines | Easy | text, sed, search | Remove empty lines and lines with only spaces; keep the order |
| no-comments | Without the comments | Easy | search, sed | Settings without comment lines and blank lines |
| unique-in-order | Once, in order | Medium | awk, text | Drop repeated lines but keep the order of first appearance |
| sum-a-column | Sum a column | Easy | awk | Total of the amounts in a CSV (answer) |
| average-per-shop | Average per shop | Medium | awk | One line per shop, two decimals, sorted by name |
| busiest-hour | The busiest hour | Medium | text, pipes, awk | Which hour of an access log has most requests? (answer) |
| slowest-requests | The slowest requests | Medium | text, pipes | The five slowest, slowest first |
| status-codes | Status codes | Easy | text, pipes, awk | How often each status code occurs, most frequent first |
| emails-in-a-mess | Addresses in a mess | Medium | regex, search | Every distinct email address in a pile of notes |
| mask-the-cards | Mask the card numbers | Hard | regex, sed | All but the last four digits replaced by `*` |
| dates-turned-round | Dates turned round | Medium | regex, sed | `24/12/2026` becomes `2026-12-24` everywhere in a file |
| between-two-marks | Between two marks | Medium | sed, awk | Only the lines between `BEGIN` and `END`, without the marks |
| csv-to-table | A readable table | Easy | text | A CSV as aligned columns |
| spaces-to-dashes | Spaces to dashes | Medium | files, loops | Rename every file with spaces in its name |
| lower-case-names | Names in lower case | Medium | files, loops, variables | Rename without overwriting a file that differs only in case |
| flatten-the-folders | Everything in one folder | Hard | files, search | Bring photos of the same name in many folders into one without losing any |
| empty-folders | Empty folders | Medium | search, files | Delete every empty folder, also those that become empty |
| big-and-old | Big and old | Medium | search, disk | Files over 1 MB not changed for 30 days, as a sorted list |
| same-content | The same file twice | Hard | search, pipes | Find files with identical content under different names |
| find-the-setting | Where is it set? | Easy | search | Which file under `etc` sets a value? (answer) |
| change-it-everywhere | Change it everywhere | Medium | sed, search | A domain name in all config files, but not in the backups |
| pack-without-cache | Pack without the cache | Medium | archives | A `.tar.gz` of a project without its `cache` and `*.tmp` |
| one-file-from-the-archive | One file from the archive | Easy | archives | Restore a single file into place |
| intact-or-not | Which download is broken? | Easy | archives | A checksum list; name the damaged file (answer) |
| readable-by-everyone | Readable by everyone | Medium | permissions, search | Find private keys that others can read, and lock them |
| who-owns-what | Files without an owner | Medium | permissions, search | Files left behind by a deleted user, given to a new owner |
| orders-from-json | Orders from JSON | Medium | json | Names and totals of unpaid orders as tab-separated lines |
| cheapest-per-category | The cheapest of each | Hard | json, pipes | The cheapest product of each category from an API answer |
| days-between | Days between two dates | Medium | variables | How many days from one date to another? (answer) |

## Write a script (`kind: script`)

A specification with a usage example, edge cases and exit codes. The checker tries inputs the task
doesn't show. The file to write starts with a comment that repeats the usage line.

| id | Title | Level | Topics | The script |
|---|---|---|---|---|
| fizzbuzz | Fizz, buzz | Easy | loops, conditions | The classic, up to a number given as argument |
| leap-year | Leap year | Easy | conditions, variables | Exit status 0 or 1, message, 1900 and 2000 |
| temperature | Celsius and Fahrenheit | Easy | conditions, variables | `convert 21C` prints `69.8F` and the other way |
| count-by-extension | What kind of files? | Medium | files, loops, arrays | Number of files per extension in a folder, also without one |
| backup-with-date | Copy with a date | Easy | files, robust scripts | `keep FILE` makes `FILE.2026-12-24`, never overwrites |
| password-check | Good enough? | Medium | conditions, regex | Rules for a password, one message per broken rule |
| palindrome | Forwards and backwards | Easy | variables, text | Ignoring case, spaces and punctuation |
| roman-numerals | Roman numerals | Hard | loops, arrays | 1 to 3999, rejects the rest |
| caesar | A secret message | Medium | text, variables | Shift letters, with `-d` to decode |
| wordcount-table | Word statistics | Medium | arrays, loops, text | The N most common words of standard input or files |
| rename-photos | Photos by date | Hard | files, loops, robust scripts | `YYYY-MM-DD_NNN.jpg` from the modification date, with `-n` to only show |
| csv-column | Pick a column by name | Hard | text, arrays, robust scripts | `csvcol price orders.csv`, error when there's no such column |
| wait-for-port | Wait until it's up | Medium | network, loops | Tries a port until it answers or a time limit passes |
| retry | Try again | Hard | loops, functions, robust scripts | `retry 5 COMMAND…` with growing pauses, returns the command's status |
| tidy-downloads | Tidy the downloads | Medium | files, loops, conditions | Sorts files into folders by type; safe to run twice |
| disk-alarm | Disk alarm | Medium | disk, conditions, scheduling | Warns on standard error above a limit, silent otherwise, for cron |
| users-report | Who can log in? | Medium | text, loops, permissions | Reads a passwd-format file: people with a login shell, id and home |
| args-parser | Options in any order | Hard | robust scripts, loops, arrays | `-o FILE`, `--output=FILE`, `-v`, `--`, helpful errors |
| merge-configs | Merge two settings files | Hard | arrays, loops, text | The second wins, order and comments of the first stay |
| tic-tac-toe | Noughts and crosses | Hard | arrays, functions, loops | Reads moves from standard input, says who wins |

## Fix the machine (`kind: fix`)

A colleague describes a symptom. Exactly one thing (or one clear set) is wrong and can be found with
ordinary tools. The checker tries whether it works again, however it was repaired, and that
nothing else was damaged.

| id | Title | Level | Topics | What's wrong (never told) |
|---|---|---|---|---|
| script-wont-start | The script won't start | Easy | permissions, variables | Not executable, and Windows line endings in the first line |
| command-vanished | All commands are gone | Easy | variables | `.bashrc` replaces `PATH` instead of extending it |
| site-says-forbidden | The site says 403 | Medium | network, permissions | A folder on the way to the page isn't accessible to the web server's user |
| port-already-taken | Port already taken | Medium | processes, network | An old copy of the server still holds the port |
| disk-is-full | No space left | Medium | disk, search | A small file system is full of one hidden, forgotten log; the service must run again |
| deleted-but-full | Full without files | Hard | disk, processes | The space belongs to a deleted file a process still has open |
| backup-is-empty | The backup is empty | Medium | robust scripts, archives | A backup script writes an empty archive every night and reports success |
| cron-never-runs | It never runs at night | Medium | scheduling, robust scripts | A crontab job works by hand but not from cron (path and environment) |
| key-refused | The key is refused | Hard | ssh, permissions | Permissions of the key and wrong user in `~/.ssh/config` |
| wrong-host | The wrong server answers | Medium | network | A stale line in `/etc/hosts` |
| endless-loop | A process gone mad | Medium | processes, loops | A script loops forever at 100% because its condition never changes; stop it and repair it |
| cannot-write-together | We can't both edit it | Medium | permissions | A shared folder without group write and setgid |
| report-is-wrong | The totals are wrong | Hard | awk, robust scripts | Quoting and a text comparison lose rows in a report script |
| names-with-spaces | It skips some files | Medium | loops, robust scripts | An unquoted loop breaks on names with spaces |
| lost-changes | My settings don't stick | Hard | files, robust scripts | The file is a link to a generated file that a job rewrites; change the source |
| log-rotation-broke | No new log lines | Hard | processes, files | The service still writes to the renamed log after rotation |
