---
title: "Git explained: commits, branches, conflicts and remotes"
description: "What a commit, the staging area, a branch, HEAD and a remote are, shown with one small script. Merge, solve a conflict, and push when it's rejected."
category: Write better scripts
keywords: [git tutorial, learn git, what is a commit, git branch, git merge, resolve merge conflict, staging area, what is HEAD, git remote origin, github ssh key, git config, git ignore file, git clone, "Please tell me who you are", "Support for password authentication was removed", "Authentication failed for https://github.com", "unable to auto-detect email address"]
related: [commands/git, guides/ssh-keys, commands/diff, guides/test-your-scripts, guides/scripts-in-containers-and-ci, howto/keep-passwords-out-of-scripts, errors/permission-denied-publickey]
exercises: [spot-the-change, your-own-key]
---

Git keeps every version of a folder. Five words are enough to understand it:

- A **commit** is one saved version of all files, with a name, a date and a sentence that says why.
- The **staging area** is the list of what goes into the next commit.
- A **branch** is a name for the newest commit in a line of work. The usual one is called `main`.
- **HEAD** is where you are now: normally on a branch.
- A **remote** is a copy of the same project somewhere else, for example on GitHub. It's usually called `origin`.

The [git page](/commands/git/) lists the commands for every day. This guide shows what they do, with one small script. You can type
everything on your own computer: it all stays in your home folder. (The practice machine on this site has no Git. We ran the examples
with Git 2.53 on Ubuntu 26.04, and again with 2.43 on 24.04, and left out lines that don't matter.)

## Once on each computer

```sh
git config --global user.name "Ada"
git config --global user.email ada@example.com
git config --global init.defaultBranch main
```

Name and address go into every commit, and everybody who gets the project can read them. As long as they are missing, `git commit` refuses:
`Please tell me who you are`, and at the end `fatal: unable to auto-detect email address`. Without the third line, Git calls the first
branch `master` (from version 3.0 on, `main`).

## The first commit

Make a folder `shop-scripts` and go there. It needs two files: `orders.csv` with two lines, one for each order, and the script
`orders.sh`, which counts them. Make the script executable with `chmod +x orders.sh`.

```sh
#!/bin/bash
count=$(wc -l < orders.csv)
echo "Orders: $count"
```

```
$ git init
Initialized empty Git repository in /home/ada/shop-scripts/.git/
$ git add orders.sh
$ git commit -m "Count the orders"
[main (root-commit) 003fd49] Count the orders
…
```

The folder is now a **repository**. All versions are in its hidden folder `.git`. If you delete that, the history is gone.

`003fd49` is the beginning of the commit's number. Git calculates it from the files, the message, the author, the date and the commit
before, so yours will be another one.

## The staging area: choose what belongs together

Now change two things. The script takes the name of the file as an argument: `file=${1:-orders.csv}` in a new second line, and then
`count=$(wc -l < "$file")`. And a new file `.gitignore` with the line `*.csv` keeps the customers' data out of the project. These are two
subjects, so make two commits:

```
$ git add .gitignore
$ git status -s
A  .gitignore
 M orders.sh
$ git commit -m "Leave the data out"
$ git add orders.sh
$ git commit -m "Take the file as an argument"
```

The first column is the staging area, the second is your folder. `M` means modified, `A` added, and `??` a file that Git doesn't know yet.
`git diff` shows what you changed and didn't add yet, `git diff --staged` what will be in the next commit.

`git add` takes the file as it is at that moment. If you edit it again, add it again.

## Look back

```
$ git log --oneline
cd61340 (HEAD -> main) Take the file as an argument
42eb613 Leave the data out
003fd49 Count the orders
```

The newest is at the top. Each commit knows the one before it, its *parent*. `git show 003fd49` shows what it changed,
`git show 003fd49:orders.sh` the whole file as it was then, and `git diff 003fd49 HEAD` everything that has changed since.
If the output is longer than the screen, `q` leaves it.

## A branch is only a name

A branch lets you try something while `main` stays as it is.

```
$ git switch -c sentence
Switched to a new branch 'sentence'
$ cat .git/HEAD
ref: refs/heads/sentence
$ cat .git/refs/heads/sentence
cd61340031d834a901142ed4fe0135b6440321ea
```

Nothing was copied. A branch is only the number of a commit, here in a small file, and HEAD says which branch you're on. With each
commit, the current branch moves forward to the new one. Change the last line to `echo "$count orders in $file"`, and commit:

```
$ git commit -a -m "Say which file was counted"
$ git log --oneline --all
faeb438 (HEAD -> sentence) Say which file was counted
cd61340 (main) Take the file as an argument
…
$ git switch main
$ tail -n 1 orders.sh
echo "Orders: $count"
```

`-a` adds every changed file that Git already knows. `git switch main` has put the old version of the file back into your folder. The
new one isn't lost: it's in the other branch. Take it over with `merge`, which always brings the *other* branch into the one you're on:

```
$ git merge sentence
Updating cd61340..faeb438
Fast-forward
…
$ git branch -d sentence
Deleted branch sentence (was faeb438).
```

*Fast-forward* means that `main` had nothing new of its own, so Git only moved the name. `branch -d` deletes the name, not the commits,
and refuses if the branch you're on doesn't have them yet.

## A conflict

If both branches have new commits, Git joins them in a *merge commit*. It opens an editor with a finished message: save it and leave.
Changes in different places fit together by themselves. When both changed the **same line**, or lines next to each other, Git can't
know what is right. Try it: change the last line in a new branch, and in another way in `main`.

```
$ git switch -c polite
  (change the last line to: echo "There are $count orders in $file.")
$ git commit -a -m "Write a whole sentence"
$ git switch main
  (change the last line to: echo "$file: $count orders")
$ git commit -a -m "Put the file name first"
$ git merge polite
Auto-merging orders.sh
CONFLICT (content): Merge conflict in orders.sh
Automatic merge failed; fix conflicts and then commit the result.
$ cat orders.sh
…
count=$(wc -l < "$file")
<<<<<<< HEAD
echo "$file: $count orders"
=======
echo "There are $count orders in $file."
>>>>>>> polite
```

Nothing is broken. Git has stopped and waits for you. `git status` lists the files under "Unmerged paths". If you'd rather not go on,
`git merge --abort` takes you back to the state before the merge.

1. **Open the file.** Above `=======` is the version of the branch you're on, below it the other one.
2. **Write what should be there**, one of the two or something new, and delete the three lines with the marks.
3. **Try it.** Run the script. `git diff --check` finds marks that you forgot.
4. **`git add orders.sh`** says that this file is solved. `git commit` finishes the merge.

```
$ ./orders.sh
orders.csv: there are 2 orders.
$ git add orders.sh
$ git commit --no-edit
[main 87183e3] Merge branch 'polite'
$ git log --oneline --graph -4
*   87183e3 (HEAD -> main) Merge branch 'polite'
|\
| * 1ffc178 (polite) Write a whole sentence
* | d749845 Put the file name first
|/
* faeb438 Say which file was counted
```

`--no-edit` takes Git's message without an editor. Always commit your own changes before you merge, so that nothing gets mixed up.

## A remote

On a server, a repository is *bare*: only the history, without files to edit. For practice, a folder can play the server:

```
$ git init --bare ~/server.git
$ git remote add origin ~/server.git
$ git push -u origin main
…
To /home/ada/server.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.
```

`origin` is now the short name of that address, and `-u` remembers that your `main` belongs to the `main` there. From now on, `git push`
and `git pull` are enough. A colleague gets a full copy, with the whole history, with `git clone ~/server.git ~/karim`.

`origin/main` in `git log` is what your computer knows about the server. It's only as new as your last contact. `git fetch` asks the
server and changes none of your files. `git pull` does the same and then takes the new commits into your branch.

## Push rejected: somebody was faster

Your colleague Karim has pushed a commit. (To play him, change a line of the script in `~/karim`, then commit and push there.) You have
made one too, a new file `README`, and don't know about his:

```
$ git push
To /home/ada/server.git
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '/home/ada/server.git'
…
```

The same last line has [other reasons too](/errors/failed-to-push-some-refs/). `(fetch first)` is the one meant here.

The history has split in two, as with two branches. The usual way out is to put your commit after his:

```
$ git pull --rebase
Successfully rebased and updated refs/heads/main.
$ git log --oneline -2
0fb5ee7 (HEAD -> main) Explain how to use it
636f31d (origin/main, origin/HEAD) Stop if the file is missing
$ git push
```

Your commit has a new number, because its parent is another one. `git pull --no-rebase` joins the two with a merge commit instead. Take
that one if you have merged a branch since your last push: a rebase takes the merge apart, and its conflicts come again.

If you both changed the same line, this stops with a conflict too. Solve it as above, then type `git rebase --continue` instead of
`git commit`. Here the upper part, `HEAD`, is what came from the server, and the lower part is yours. `git rebase --abort` goes back.

**Never answer a rejected push with `--force`.** It replaces what's on the server, and Karim's commit is gone from there.

## GitHub and GitLab

They are servers for such repositories, with a website for reading and discussing the changes. To write there from the shell, use an SSH key:

1. [Make a key](/guides/ssh-keys/) if you have none, and copy the line that `cat ~/.ssh/id_ed25519.pub` prints. The file **with** `.pub`.
2. Paste it on the website. GitHub: "Settings", "SSH and GPG keys", "New SSH key". GitLab: "Edit profile", "Access", "SSH keys".
3. Try it with `ssh -T git@github.com`, or `git@gitlab.com`. The first time, `ssh` shows a fingerprint. Compare it with the one in the
   documentation of GitHub or GitLab before you type `yes`. The answer contains your user name. When GitHub adds that it
   "does not provide shell access", that's still a success.
4. Create a repository on the website, **without** a README or licence file: your project has its own history already.
5. **Look at `git log -p` before you push to a public place.** It shows what each commit changed. A password that you deleted last week is
   still in there. Change such a password, and [keep it out of the script](/howto/keep-passwords-out-of-scripts/).
6. Connect your folder with the new repository. If you have practised with `~/server.git`, first take that away:

```sh
git remote remove origin        # only if there is one: git remote -v shows it
git remote add origin git@github.com:ada/shop-scripts.git
git push -u origin main
```

In a team, changes usually come in a branch. You push it with `git push -u origin sentence`, and ask on the website for it to be merged:
a *pull request* on GitHub, a *merge request* on GitLab. Somebody else reads it first, and `main` stays a version that works.

## Usual mistakes

More messages, and how to undo things, are on the [git page](/commands/git/).

| Message | What to do |
|---|---|
| `nothing added to commit but untracked files present` | Git doesn't know the new files yet. `git add` them first |
| `error: src refspec main does not match any` | There's no commit yet, or your branch has another name. `git branch` lists them |
| `error: remote origin already exists.` | Look with `git remote -v`. If the address is wrong, `git remote remove origin`, then add the right one |
| `Your local changes to the following files would be overwritten by checkout`, or `cannot pull with rebase: You have unstaged changes` | Commit first, or put the changes aside: `git stash`, later `git stash pop` |
| `fatal: refusing to merge unrelated histories` | The repository on the website was created with a file. Join the two: `git pull --no-rebase --allow-unrelated-histories origin main` |
| `` syntax error near unexpected token `<<<' `` | A script still has the marks of a conflict in it |
| GitHub asks for a password and refuses it: `Support for password authentication was removed`, then `fatal: Authentication failed for 'https://github.com/…'` | The address begins with `https://`. Take the one with `git@github.com:`, or a token instead of the password |
