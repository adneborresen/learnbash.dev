---
title: git
description: "Keeps every version of a project: the ten commands for every day, and how to undo a commit or throw away changes."
category: Disk and system
keywords: [version control, undo last commit, undo git add, discard changes, git reset, git restore, commit, push, repository, gitignore, github, "not a git repository"]
usage: git [OPTION]... COMMAND [ARGUMENT]...
options:
  - flags: ["-C"]
    arg: FOLDER
    text: Work in this folder instead of the current one, for scripts.
  - flags: ["-m", "--message"]
    arg: TEXT
    text: With commit, describe the change with this text instead of opening an editor.
  - flags: ["-s", "--short"]
    text: With status, print one short line for each file.
  - flags: ["--staged"]
    text: With diff, show what will be in the next commit; with restore, take a file out of it.
  - flags: ["-p", "--patch"]
    text: With add, choose piece by piece; with log, show what each commit changed.
  - flags: ["--amend"]
    text: With commit, replace the last commit instead of adding one.
  - flags: ["--oneline"]
    text: With log, show one line for each commit.
  - flags: ["--source"]
    arg: COMMIT
    text: With restore, take the file from this commit instead of the last one.
  - flags: ["--stat"]
    text: Show only which files changed, and by how many lines.
  - flags: ["--soft"]
    text: With reset, take back commits and keep their changes, ready for the next commit.
  - flags: ["--hard"]
    text: With reset, take back commits and delete all changes in the files as well.
  - flags: ["--no-edit"]
    text: Use the message git suggests, without opening an editor.
  - flags: ["--rebase"]
    text: With pull, put your own new commits after the ones you fetch, without an extra commit that joins them.
  - flags: ["-u", "--set-upstream"]
    text: With push, remember where this branch goes, so that git push alone is enough next time.
  - flags: ["--porcelain"]
    text: With status, print a form that stays the same in all versions, for scripts.
  - flags: ["--cached"]
    text: With rm, stop following a file but leave it in the folder; with diff, the same as --staged.
  - flags: ["-a", "--all"]
    text: With commit, take every changed file that git already follows, without git add.
  - flags: ["-c", "--create"]
    arg: NAME
    text: With switch, create a new branch with this name and go there.
  - flags: ["-b"]
    arg: NAME
    text: With checkout, create a new branch with this name and go there; the older way to write git switch -c.
  - flags: ["-n", "--dry-run"]
    text: With clean, only show what would be deleted.
  - flags: ["-f", "--force"]
    text: With clean, really delete; with push, replace what is on the server, including other people's commits.
  - flags: ["--ff-only"]
    text: With pull, stop if both sides have new commits, instead of joining them.
  - flags: ["--abort"]
    text: With merge or rebase, give up and go back to the state before.
related: [commands/diff, commands/ssh-keygen, howto/recover-a-deleted-file, howto/keep-passwords-out-of-scripts, guides/scripts-in-containers-and-ci, guides/git-basics]
exercises: []
---

`git` isn't on this practice machine, so the output here comes from another one. This page covers what you need to
keep your scripts safe. It isn't a course: that's [Git step by step](/guides/git-basics/).

## Every day

```sh
git clone git@github.com:ada/shop-scripts.git   # get a project, once
git status                                      # what have I changed?
git diff                                        # what exactly?
git add backup.sh                               # this goes into the next commit
git commit -m "Put the date in the file name"   # save it, with a sentence that says why
git pull                                        # get what the others did
git push                                        # send them what I did
```

A changed file goes through three stages: changed, *staged* with `git add`, and saved with `git commit`. Until
`git push`, commits exist only on your machine, and that's the time when mistakes are easy to undo.

`git log --oneline` lists the commits, `git show 8302dd9` shows one of them, and `git init` turns a folder into a new
project.

To try something out, make a branch: `git switch -c dry-run`. Commit there as you like. `git switch main` goes back to
the version that works, and `git merge dry-run`, typed there, takes your attempt over. Older instructions use
`git checkout` for this: `git checkout -b dry-run` and `git checkout main`.

## What will be in the commit?

```sh
git status
```

```
On branch main
Your branch is up to date with 'origin/main'.

Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
	modified:   backup.sh

Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   cleanup.sh

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	.env
```

Only the first group goes into the commit. *Untracked* files are ones that `git` has never been told about. To see
the lines and not just the names:

```sh
git diff --staged
```

```
diff --git a/backup.sh b/backup.sh
index b2a357d..6b47506 100644
--- a/backup.sh
+++ b/backup.sh
@@ -1,2 +1,2 @@
 #!/bin/bash
-tar -czf backup.tar.gz shop
+tar -czf "backup-$(date +%F).tar.gz" shop
```

`git diff` without `--staged` shows the opposite: what *won't* be in the commit yet. If the output is long, `git` opens
it in `less`; `q` leaves it.

## Undo

| You want to | Command |
|---|---|
| take a file out of the next commit, and keep the change | `git restore --staged backup.sh` |
| correct the last commit's message | `git commit --amend -m "Better text"` |
| add a forgotten file to the last commit | `git add cleanup.sh`, then `git commit --amend --no-edit` |
| undo the last commit, and keep the changes | `git reset --soft HEAD~1` |
| undo a commit that others have already | `git revert 8302dd9` |
| put changes aside for a moment | `git stash`, and later `git stash pop` |

`--amend` and `reset` rewrite the history. That's fine as long as you haven't pushed the commit. `git status` tells you:
"Your branch is ahead of 'origin/main' by 1 commit" means that one hasn't been pushed. Once it has, use `git revert`.
It adds a new commit that does the opposite, and nobody else gets into trouble.

## Throw changes away

These delete work that was never committed, and `git` can't bring it back. Look first:

```sh
git diff backup.sh       # what would be lost
git restore backup.sh    # back to the last commit (or to what you staged)
```

`git restore backup.sh` also brings the file back if you've deleted it, and `git restore --source 8302dd9 backup.sh`
gets it the way it was in that commit. In older instructions, the first of the two is `git checkout -- backup.sh`.

The same for files that `git` doesn't know, with `-n` to look and `-f` to delete. It takes everything that isn't in
`.gitignore`, so a forgotten `.env` too, and new folders only if you add `-d`:

```sh
git clean -n
git clean -f
```

`git reset --hard` throws away the changes in **all** files `git` follows. If you aren't sure, `git stash` does the same to
your files, but keeps a copy.

What was committed once is rarely lost, even after a `reset`. `git reflog` lists where you have been, and
`git switch -c rescue 8302dd9` makes a branch from it.

## Keep secrets and rubbish out

List what never belongs in the project in a file called `.gitignore`:

```
.env
*.log
backup-*.tar.gz
```

It works only for files that `git` doesn't follow yet. For one that slipped in, `git rm --cached .env` stops that and
leaves the file in the folder. The old commits still contain it. If a password was pushed, change the password:
deleting the file doesn't help any more.

## In scripts

```sh
git -C /srv/shop pull --ff-only          # in another folder; stop if both sides have new commits
git rev-parse --short HEAD               # the version, such as 8302dd9
cd "$(git rev-parse --show-toplevel)"    # to the project's main folder
if [ -n "$(git status --porcelain)" ]; then
  echo "There are changes that aren't committed." >&2
  exit 1
fi
```

A new script needs the right to run, and `git` remembers that too: `chmod +x backup.sh` before `git add`.

## Usual mistakes

- **"Please tell me who you are"**: `git` writes your name into every commit. Set it once with
  `git config --global user.name "Ada"` and `git config --global user.email ada@example.com`.
- **"The current branch dry-run has no upstream branch"**: the first push of a new branch has to say where it goes,
  `git push -u origin dry-run`. After that, `git push` is enough.
- **"! [rejected] main -> main (fetch first)"**, or **"Need to specify how to reconcile divergent branches"** from
  `git pull`: somebody has pushed before you. `git pull --rebase` puts your commits after theirs, then `git push`
  works. Don't use `--force`: it deletes their commits.
- **"CONFLICT"**: two people changed [the same lines](/guides/git-basics/#a-conflict). In the file, both versions stand between `<<<<<<<` and `>>>>>>>`.
  Correct it, then `git add` the file and do what `git status` says. To go back to before, use `git rebase --abort` or
  `git merge --abort`.
- **"You are in 'detached HEAD' state"**: you're looking at an old version. `git switch -` brings you back.
- **"fatal: not a git repository"**: you're in the wrong folder.
- **`git add .` takes everything**, also files that you didn't mean. Read `git status` before the commit.
- **`git commit` opens a strange editor.** You left out `-m`. In `vi`, type `:q!` and Enter to
  [get out](/howto/leave-vim/); without a message, there's no commit.
- **"Permission denied (publickey)"**: the server doesn't know your [SSH key](/errors/permission-denied-publickey/).
