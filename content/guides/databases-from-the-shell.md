---
title: Databases from the command line
description: "PostgreSQL, MariaDB, MySQL and SQLite in the terminal: get in, run a query from a script, backup and restore, import a CSV file, and the usual errors."
category: Work on servers
keywords: [psql, mysql command line, mariadb, sqlite3, pg_dump, mysqldump, peer authentication failed, "access denied for user root@localhost", "role does not exist", import csv into database, "can't connect to local server through socket", redis-cli]
related: [guides/backups, howto/keep-passwords-out-of-scripts, guides/read-csv-and-json, guides/secure-scripts, guides/website-is-down, commands/systemctl, guides/cron]
exercises: [backup-is-empty, split-the-record]
---

You look after a server, and an application on it has a database. This page shows how to get in, look around, take a value out for a script,
make a backup and put it back. You need very little SQL for that.

(The practice machine on this site has no database. The examples ran on Ubuntu 24.04 with PostgreSQL 16, MariaDB 10.11 and SQLite 3.45, and
again on 26.04 with PostgreSQL 18 and MariaDB 11.8, with the same results.)

## Get in, look around, leave

| | PostgreSQL | MariaDB, MySQL | SQLite |
|---|---|---|---|
| Get in | `sudo -u postgres psql` | `sudo mariadb`, or `sudo mysql` | `sqlite3 shop.db` |
| List the databases | `\l` | `SHOW DATABASES;` | each file is one |
| Go into one | `\c shop` | `USE shop` | |
| List its tables | `\dt` | `SHOW TABLES;` | `.tables` |
| The columns of a table | `\d orders` | `DESCRIBE orders;` | `.schema orders` |
| Leave | `\q` | `exit` | `.quit` |

SQL is the language of the databases. Its commands end with a semicolon. If you forget it, the program waits for more, and the prompt changes
to `shop-#`, `->` or `...>`. Type `;` and press Enter. If a long list ends with `(END)` or `:`, <kbd>q</kbd> takes you back.

In MySQL, write `mysql` and `mysqldump` wherever this page says `mariadb` and `mariadb-dump`. Most of the rest is the same.

## Why it works with sudo and without a password

On Ubuntu and Debian, both servers ask Linux who you are. The Linux user `postgres` may be the user `postgres` of PostgreSQL, and `root` may
be the `root` of MariaDB. In PostgreSQL this is called **peer authentication**. That's why `psql` without `sudo` says:

```
psql: error: connection to server on socket "/var/run/postgresql/.s.PGSQL.5432" failed: FATAL:  role "ada" does not exist
```

A *role* is a user of the database. You can make one with your own name. It needs no password on this machine. This one may read all
PostgreSQL databases, and `shop` in MariaDB, but can't change anything:

```sh
sudo -u postgres createuser ada
sudo -u postgres psql -c 'GRANT pg_read_all_data TO ada'
sudo mariadb -e "CREATE USER ada@localhost IDENTIFIED VIA unix_socket; GRANT SELECT ON shop.* TO ada@localhost"
```

The last line is for MariaDB. MySQL wants `IDENTIFIED WITH auth_socket` there. For scripts on the same server, that's the best way: there is no
password that somebody could find.

## One query from a script

`-c` or `-e` runs a query and ends. By default PostgreSQL draws a table. These options leave out the frame and the names of the columns:

```
$ psql shop -XAt -c 'SELECT * FROM orders'
1041|Ines O'Brien|Bergen|59.90
1042|Jonas Weber|Oslo|12.50
$ mariadb shop -N -B -e 'SELECT COUNT(*) FROM orders'
2
$ sqlite3 -csv shop.db 'SELECT * FROM orders'
1041,"Ines O'Brien",Bergen,59.9
1042,"Jonas Weber",Oslo,12.5
```

`psql` puts `|` between the columns, or whatever you give after `-F`. `-X` ignores personal settings, and `--csv` writes CSV with the names
on top. `mariadb` separates with tabs. So a value goes into a variable, and rows into a [loop](/syntax/read-lines/):

```sh
count=$(psql shop -XAt -c 'SELECT count(*) FROM orders') || exit 1
psql shop -XAt -c "SELECT id, city FROM orders" | while IFS='|' read -r id city; do echo "order $id goes to $city"; done
```

A file with several commands is read with `psql shop -f changes.sql`. **After an error, `psql` goes on with the next command, and its exit
status is 0.** With `-v ON_ERROR_STOP=1` it stops and returns 3. `mariadb shop < changes.sql` stops by itself.

## Values from outside

Never put a text from outside into the SQL as it is. A name such as `Ines O'Brien` breaks the command, and a bad one changes it. Here, a
"name" with quotes returns all orders:

```
$ name="x' OR 'a' = 'a"
$ psql shop -XAt -c "SELECT id FROM orders WHERE customer = '$name'"
1041
1042
```

`psql` can do it safely. Hand the value over with `-v`, and write `:'name'` in the SQL, which puts it into quotes correctly:

```sh
psql shop -XAt -v ON_ERROR_STOP=1 -v name="$name" \
  <<< "SELECT id FROM orders WHERE customer = :'name'"
```

This finds nothing, as it should. It works only for SQL from the [input](/syntax/here-string/) or a file. With `-c`, you get
`syntax error at or near ":"`.

`mariadb` and `sqlite3` have nothing as simple. Turn the text into hexadecimal digits first, which can't contain a quote. For more than a few
such lines, use a language that can do this better, such as [Python](/guides/bash-or-python/).

```sh
hex=$(printf '%s' "$name" | od -An -v -tx1 | tr -d ' \n')
mariadb shop -N -B -e "SELECT id FROM orders WHERE customer = _utf8mb4 x'$hex'"
sqlite3 shop.db "SELECT id FROM orders WHERE customer = CAST(x'$hex' AS TEXT)"
```

## When a password is needed

An application usually has its own user with a password, and so has everybody who comes over the network. Don't write the password into the
command: it would be in the history and in [the list of processes](/howto/keep-passwords-out-of-scripts/). Both programs read a file in your
home folder. Create it in an editor, and make it private with `chmod 600`.

`psql` and `pg_dump` read `~/.pgpass`. It has a line for each database, in the form `host:port:database:user:password`, for example
`localhost:5432:shop:shop:lamp-1971`. `mariadb`, `mysql` and their dump programs read `~/.my.cnf`:

```
[client]
user=shop
password=lamp-1971
```

Then `mariadb shop` and `psql -h localhost -U shop shop` get in without asking. `-h localhost` matters: without it, `psql` goes through the
socket, a file for connections inside the machine, and there your Linux name counts, not the password. If others can read `.pgpass`, `psql` says
so and doesn't use it. `mariadb` says nothing. In `.pgpass`, write a `\` in front of each `:` or `\` of the password. In `.my.cnf`, put a
password with a `#` into double quotes, otherwise the password ends there. A script can have a file of its own: `PGPASSFILE=/etc/shop/pgpass`, or
`--defaults-extra-file=/etc/shop/my.cnf` as the **first** option.

## Backup

Don't copy the files of a running database. Some changes are still in memory or in a second file, and others arrive while you copy. We tried it
with SQLite: a program had just written 200 orders and still had the database open. In the copy made with `cp` there were 0 orders, because the
new ones were in a second file, `live.db-wal`. In the copy made with `.backup` there were 200.

So let the database make the copy. The file is called a *dump*. After `umask 077`, nobody else can read the files that you create in this
terminal. There are names, addresses and the hashes of passwords in them.

```sh
umask 077
sudo -u postgres pg_dump -Fc shop > shop.dump
sudo -u postgres pg_dumpall --globals-only > roles.sql
sudo mariadb-dump --single-transaction --routines --events shop | gzip > shop.sql.gz
sudo mariadb-dump --system=users --insert-ignore > users.sql
sqlite3 shop.db ".backup shop-copy.db"
```

`roles.sql` and `users.sql` contain the users of the database, which aren't in the dump of `shop`. MySQL has no `--system=users`. `-Fc` is a
compressed format for `pg_restore`. `--single-transaction` saves the state of one moment without locking the tables, as long as they are of
the usual kind, InnoDB. `--routines --events` adds programs that are stored in the database, which are left out otherwise. When the dump of
MariaDB is complete, `gunzip -c shop.sql.gz | tail -n 1` says `-- Dump completed on …`.

How to run a backup every night, and how to notice when it fails, is in [Backups that work](/guides/backups/#databases).

## Restore

**Restore into a new, empty database first.** A dump from `mariadb-dump` deletes each table before it fills it. If you read it into the
running database, everything since the backup is gone, without a question.

```sh
sudo -u postgres createdb -O shop shop_test
sudo -u postgres pg_restore -d shop_test < shop.dump
sudo mariadb -e 'CREATE DATABASE shop_test'
gunzip -c shop.sql.gz | sudo mariadb shop_test
```

On a new server, read the users in before that: `sudo -u postgres psql < roles.sql` and `sudo mariadb < users.sql`. The message
`role "postgres" already exists` does no harm. `-O shop` gives the new database to the role `shop`. The `<` is there on purpose: your shell
opens the file, because the user `postgres` usually can't look into your home folder. For SQLite, the copy is an ordinary database file.

Look at the tables and count the rows. If all is well, stop the application, and put the new database in place of the old one. In
`sudo -u postgres psql`, give them new names: `ALTER DATABASE shop RENAME TO shop_old;`, then `ALTER DATABASE shop_test RENAME TO shop;`.
MariaDB can't rename a database. There, make a dump of what `shop` contains now, and then read the old dump into `shop`.

## Import a CSV file

The columns must be in the same order as in the table. The first line has names and is left out:

```sh
psql -h localhost -U shop shop -c "\copy orders FROM 'new.csv' WITH (FORMAT csv, HEADER)"
sqlite3 shop.db '.import --csv --skip 1 new.csv orders'
mariadb shop -vv -e "LOAD DATA LOCAL INFILE 'new.csv' INTO TABLE orders
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' IGNORE 1 LINES; SHOW WARNINGS"
```

PostgreSQL takes all lines or none. The others take what they can. In MariaDB, a price of `five` became `0.00`, and a line with a known number
was skipped, both without an error. So read the warnings. SQLite named the skipped line, but kept the word `five` as the price. MySQL refuses at
first: `Loading local data is disabled`.

## How big is it?

In `psql`, `\l+` has a column with the size of each database, and `\dt+` one for each table. For SQLite, look at the file: `ls -lh shop.db`.
For MariaDB, in MB:

```sh
sudo mariadb -e "SELECT table_schema, ROUND(SUM(data_length + index_length) / 1024 / 1024, 1) AS mb
  FROM information_schema.tables GROUP BY table_schema"
```

## Redis

Redis keeps values under names, in memory. Its program is `redis-cli`, in the package `redis-tools`. Without a command it opens a prompt of its own; with one, it
answers and ends:

```sh
redis-cli ping
redis-cli set shop:open yes
redis-cli get shop:open
redis-cli --scan --pattern 'cache:*'
```

```
PONG
OK
yes
cache:2
cache:1
```

- **Look with `--scan`, not with `KEYS`.** `KEYS '*'` stops the server for everybody until it has gone through all names.
- **Delete many:** `redis-cli --scan --pattern 'cache:*' | xargs -r -d '\n' redis-cli del`. Without `-d '\n'`, `xargs` cuts a name with a space
  into two, and deletes the wrong keys. `FLUSHALL` deletes everything, in all databases, without asking.
- **In a script, write `redis-cli -e`.** Without `-e`, the [exit status](/syntax/exit-status/) is 0 even after an error such as `ERR unknown command`.
- **Password:** put it into the variable `REDISCLI_AUTH`. With `-a`, others can see it in the list of processes. `NOAUTH Authentication required.` means that
  it's missing.
- **Backup:** `redis-cli --rdb redis.rdb` fetches a copy of everything.

We ran this with Redis 8.

## When it doesn't work

| Message | What it means |
|---|---|
| `FATAL: Peer authentication failed for user "shop"` | You said `-U shop`, but aren't the Linux user `shop`. Add `-h localhost`, then the password counts |
| `FATAL: password authentication failed for user "shop"` | The password is wrong, or there is no such role: the message is the same |
| `FATAL: database "ada" does not exist` | You gave no database, so `psql` took your name: `psql shop` |
| `Access denied for user 'root'@'localhost'` | You aren't root: `sudo mariadb` |
| `Access denied for user 'shop'@'localhost' (using password: NO)` | No password was sent: `-p` asks for it, `~/.my.cnf` holds it |
| `Can't connect to local server through socket '/run/mysqld/mysqld.sock' (2)` | MariaDB isn't running: `systemctl status mariadb`. In MySQL it's `local MySQL server` |
| `connection to server on socket … failed: No such file or directory` | PostgreSQL isn't running: `pg_lsclusters` says `down`. Older versions say `could not connect to server` |
| `could not change directory to "/home/ada": Permission denied` | Only a note from older versions, such as the one of Ubuntu 22.04. The command works |
| `connection to server at "db02" … failed: Connection refused` | Nothing listens there. By default, both servers accept connections only from their own machine |
| `no pg_hba.conf entry for host "…"` | PostgreSQL listens, but its file `pg_hba.conf` has no line that lets this address in |
| `server version mismatch` | `pg_dump` is older than the server. Use the one that belongs to the server |
| `database is locked` | SQLite: another program is writing. `sqlite3 -cmd '.timeout 5000' shop.db` waits for up to 5 seconds |

On Ubuntu, don't trust `systemctl status postgresql`: it says `active (exited)` even when the server couldn't start. The reason is often in the
log: `/var/log/postgresql/`, or `sudo journalctl -u mariadb`. See [read logs](/guides/read-logs/).

## Usual mistakes

- **`mariadb -u shop -p lamp-1971`.** After `-p` there must be no space, so `lamp-1971` is taken for the name of a database:
  `Access denied for user 'shop'@'localhost' to database 'lamp-1971'`. Write `-p` alone, and it asks.
- **`sqlite3 shpo.db`**, with a mistyped name, isn't an error. It creates an empty file, and later says `no such table`. `-readonly` prevents that.
- **`DELETE` or `UPDATE` without `WHERE`** changes every row. Try the condition with `SELECT` first, and type `BEGIN;` before the change. `ROLLBACK;`
  takes it back, `COMMIT;` keeps it.
- **Opening port 5432 or 3306 to everybody** because an office computer should get in. Use a [tunnel](/commands/ssh/) instead:
  `ssh -N -L 5433:localhost:5432 ada@db01`, and in a second terminal `psql -h localhost -p 5433 -U shop shop`. For MySQL and MariaDB, write
  `-h 127.0.0.1`: with `localhost`, `mysql` ignores the port and takes the database on your own computer.
