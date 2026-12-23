---
title: "failed to push some refs"
description: "Git didn't send your commits. The words in brackets above this line say why: fetch first, non-fast-forward, src refspec, remote rejected. What to do in each case."
category: Running commands
keywords: ["error: failed to push some refs to", "[rejected] main -> main (fetch first)", "non-fast-forward", "Updates were rejected because the remote contains work", "tip of your current branch is behind", "src refspec main does not match any", "refusing to merge unrelated histories", "remote rejected", "Need to specify how to reconcile divergent branches", "has no upstream branch", "force-with-lease", "git push rejected", "Your branch and have diverged", diverged branches]
related: [guides/git-basics, commands/git, errors/permission-denied-publickey]
exercises: []
---

## What it means

```
$ git push
To /home/ada/server.git
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '/home/ada/server.git'
```

"Refs" are branches and tags. This line only says that one of them wasn't sent. Your commits are safe on your computer, and nothing
has changed on the server. The reason is in the lines above it. (This practice machine has no Git, so the examples can't be run here.)

| It says | It means |
|---|---|
| `(fetch first)` or `(non-fast-forward)` | [The server has commits that you don't have](#there-are-commits-that-you-dont-have) |
| the same, after `--amend` or a rebase | [You have changed commits that were already there](#you-have-changed-a-commit-that-was-already-there) |
| `src refspec main does not match any` | [You have no branch of this name](#src-refspec-main-does-not-match-any) |
| `[remote rejected]` | [The server doesn't want it](#remote-rejected) |
| `(already exists)` | The tag is there already and points to another commit. Give yours a new name |

## There are commits that you don't have

Somebody else has pushed, or you did, from another computer. Get their commits, put yours behind them, and push again:

```
$ git pull --rebase
Successfully rebased and updated refs/heads/main.
$ git push
```

If it stops with a conflict, both have changed the same lines. The guide shows
[how to solve one](/guides/git-basics/#push-rejected-somebody-was-faster). `git rebase --abort` takes you back to where you were.

**Don't use `--force` here.** It throws the other commits on the server away.

A plain `git pull` often stops with `Need to specify how to reconcile divergent branches`. It wants to know which of two ways you
prefer. `--rebase` puts your commits behind the others, `--no-rebase` joins both with an extra commit. To answer once and for all:

```sh
git config --global pull.rebase true
```

## The repository on the website isn't empty

You made it with a README or a licence file, and your own project has a history too. Then the first push is rejected with
`(fetch first)`. Join the two, once:

```sh
git pull --rebase origin main
git push -u origin main
```

If you merge instead, Git says `fatal: refusing to merge unrelated histories`. It wants to hear that you mean it:

```sh
git pull --no-rebase --allow-unrelated-histories origin main
```

## You have changed a commit that was already there

After `git commit --amend` or a rebase, your commit is a new one, and the old one is still on the server. `git status` says that your
branch and `origin/main` "have diverged". `git pull` would bring the old commit back, next to the new one.

If you work on this branch alone, replace the old one:

```sh
git push --force-with-lease
```

That's a careful `--force`: if the server has a commit that your computer hasn't heard of, it refuses, with `(stale info)`. Don't
type `git fetch` just before it. Then your computer has heard of it, and the commit is thrown away.

If others use the branch, don't replace anything. Directly after the `--amend`, this goes back to the old commit and keeps your changes, for a commit
of their own:

```sh
git reset --soft 'HEAD@{1}'
git commit -m "Correct the total"
git push
```

## 'src refspec main does not match any'

You asked for the branch `main`, and there's none on your computer. Look:

```
$ git status
On branch master
```

- **Your branch has another name**, often `master`. Rename it with `git branch -m main`, or push the one that you have.
- **`No commits yet`.** An empty branch doesn't exist for Git. First `git add` and `git commit`.
- **A typing mistake** in the name.

## 'remote rejected'

The commits arrived, and the server said no. Read the lines that begin with `remote:`. They come from there:

```
remote: main is protected
 ! [remote rejected] main -> main (pre-receive hook declined)
```

- **The branch is protected.** Give your work a branch of its own, `git switch -c my-change`, push that one with
  `git push -u origin my-change`, and ask on the website for it to be merged.
- **A file is too big** (GitHub takes no file over 100 MB), **or it contains a key or password.** Deleting the file in a new commit doesn't
  help, because the old commit still contains it. If it's in the last commit only: `git rm --cached big.iso`, then
  `git commit --amend`, and push again. A password that has been on the way should be changed all the same.
- **`branch is currently checked out`.** The other side is a normal folder in which somebody works. Push to a repository made with
  `git init --bare`.

## Usual mistakes

- **Reading only the last line.** It's the same in all these cases.
- **`The current branch topic has no upstream branch`.** That's another message: the first push of a branch has to say where to. Type
  `git push -u origin topic`.
- **`Permission denied (publickey)`** or a question for a password: [your key](/errors/permission-denied-publickey/) is missing there, and it has
  nothing to do with your commits.
