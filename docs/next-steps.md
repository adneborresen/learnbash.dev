# Next steps

What the site still needs, and who can do it. Everything in this list needs a person, an account, a
device or a decision; what a test can prove is proven already (see [authoring.md](authoring.md)).
Delete an item when it's done.

## Before and after the release

- **Merge the pull requests in order**: the parallel tests of CI, the usage counts without crawlers, then the
  branch with the new content, which contains both. Merging to `main` publishes the site.
- **After the release, once**: older messages in the database still have a hash of the sender. This empties it, as the
  privacy page promises:

  ```sh
  npx wrangler d1 execute learnbash-feedback --remote --command "UPDATE feedback SET sender = ''"
  ```

- **Rate limit** in the Cloudflare dashboard: a rule for `/api/*`, for example 60 requests a minute from one
  address. The server limits messages, but not the counts.
- **Google Search Console** and Bing Webmaster Tools: register the site and submit `https://learnbash.dev/sitemap.xml`. After a few
  weeks, the list of real searches shows which pages are missing. That is better than guessing.
- **Secret scanners** may report the private keys in challenges 1613 to 1616 and in `practice/key-refused`. They were made for the exercises
  and open nothing.

## Try it with people

The tests prove that the exercises can be solved. They don't prove that a beginner understands them.

- **Five beginners, one hour each**, thinking aloud, without help. Start with part 1. Then look closely at these, which rest
  on the most difficult ideas: 305 (match the whole line), 308 (correct the label), 311 (either status),
  402 (throw it away), 705 (line by line), 1114 (traffic report).
- **After the release, `npm run stats`** each week: a sudden drop in "solved %", or many "hint 3", marks an exercise that needs work.
  `npm run feedback` shows what people write.

## Try it on real devices

Browser tests run with Chromium, and in CI also with others. They don't show how it feels on a phone, or whether a phone has enough memory.

- An iPhone and a cheaper Android phone: does Linux start, does the keyboard leave enough room, does the key bar work?
- Exercises that need the most typing or the widest output: 905, 915, 1210, 1308, 1311, 1406, 1408, 1411, 1605, 1615, 1704, 1705, 1707,
  and in the practice area tic-tac-toe, rename-photos and retry.
- A screen reader (VoiceOver or NVDA) with one exercise from start to end.

## Have it read by someone who knows

Every example with a Run button runs in the machine of the site. Pages about systemd, disks, firewalls and web servers were tried on an
emulated Ubuntu 24.04 server with systemd, `scripts/server-lab.sh`, and what the site says about 26.04 on one with 26.04 (not on Debian, Fedora
or real hardware). Small examples were also tried in containers of Ubuntu 26.04, Debian 13 and Fedora. These come from documentation and knowledge only:

- **macOS**: the different options of `date`, `sed -i`, `stat`, `find`, `ps`, `dscl`, and what Homebrew installs. Best places to start:
  `guides/linux-and-macos`, `guides/bash-sh-zsh`, and the last sections of the step-by-step guides.
- **Windows and WSL**: `guides/from-windows`, `guides/open-a-terminal`, and in `guides/share-folders` how Windows connects to a share.
- **A Mac and a Windows desktop**: the lines for them in `howto/open-a-file-from-the-terminal` and `howto/tell-me-when-it-is-done`. The latter also
  has commands for Telegram, Slack and Discord that need a bot or a webhook.
- **Pictures, sound and films**: the HEIC loop in `howto/convert-pictures` with photos of a real iPhone, and one film of a new phone with
  `howto/convert-audio-and-video`. We only had files that we made ourselves.
- **Newer tools** (`guides/modern-tools`): the lines for Fedora, Alpine and the Mac. In `guides/fun-in-the-terminal`, the links to Bandit and Advent
  of Code couldn't be opened from the machine on which the page was written.
- **Keyboards** (`howto/type-special-characters`): the keys come from the layouts in Linux and in VS Code, and nobody has pressed them all. Those for
  Nordic and Swiss Macs come from Linux's copies of the Mac layouts. For the Danish Mac, the key for `|` is missing.
- **Installing Linux** (`guides/install-linux`): only the check of the image and `dd` were tried. Somebody should follow the page once from the
  stick to the desktop, on a computer with Windows 11 and BitLocker, and look at three things: can Windows shrink `C:` while BitLocker is on, what the
  installer says about it, and what it asks with Secure Boot. Rufus, balenaEtcher, UTM and VirtualBox, and the Raspberry Pi, weren't tried either.
- **Fedora and Red Hat on a real server**: `commands/dnf`, the second half of `howto/install-updates-automatically` (sources disagree where
  `dnf5` looks for its settings), `guides/selinux` and `commands/firewall-cmd` (both tried on Ubuntu, with other default rules), `nmtui`,
  the names of packages and services in `guides/share-folders`, `guides/wireguard` and `guides/build-from-source` (there also Alpine and Debian's
  backports), `semanage port` in `howto/stop-password-guessing-on-ssh`, the dates that `commands/logrotate` shows for Fedora, and in
  `commands/ulimit` how a wrong limit locks people out.
- **Ubuntu's installer**: how much of the disk it gives to the system, in `guides/lvm`.
- **Certificates**: `guides/host-a-website` was tried with Let's Encrypt's test server, not with the real one. Its limits, and the lifetime of
  certificates in `howto/when-does-a-certificate-expire`, change now and then.
- **Machines that don't start** (`howto/forgotten-password`, `commands/chroot`, `commands/fsck`): tried on an emulated Ubuntu server with BIOS. Missing: a
  real live USB stick or a provider's rescue system, `grub-install` with UEFI, `rd.break` on Fedora and Red Hat, Debian.
- **Disks and networks** (`howto/is-the-disk-failing`, `howto/how-fast-is-the-network`): a disk that really fails, the values of `iw` with real
  Wi-Fi. `howto/change-the-dns-server`: a real Debian server, and Fedora.
- **A new version**: `howto/upgrade-to-a-new-ubuntu` was done once from 24.04 to 26.04, not with a desktop, and Debian's lines not at all.
- **RAID and encrypted disks** (`guides/raid`, `guides/encrypt-a-disk`): tried on emulated servers with empty test disks. Missing: a real disk that
  breaks, Fedora and Red Hat, VeraCrypt, and encrypting a stick in a window.
- **Temperature and battery** in `howto/what-hardware-is-this`: on a real laptop, and `sensors` on a Raspberry Pi.
- **Old devices** (`errors/no-matching-host-key-type`): tried with old settings of a new SSH server, not with a real old router or switch.
- **Mail**: `howto/send-an-email`.
- **GitHub and GitLab**: the names in their menus and what `ssh -T` answers, in `guides/git-basics`. They change often.
- **WireGuard with real devices** (`guides/wireguard`): the app on a phone, port forwarding in a router at home, and a server that also runs Docker.
- **CI services**: the workflow files in `guides/test-your-scripts` and `guides/scripts-in-containers-and-ci`.
- **A break-in** (`howto/was-my-server-hacked`): somebody with legal knowledge should read the sentence about the GDPR and its 72 hours, and somebody who has
  cleaned up after a real one the rest. `rkhunter` and `clamscan` weren't run, and nothing on a running Fedora.
- **Services of others**: Healthchecks.io in `guides/monitor-a-server`, S3 of a real provider in `guides/backups`, Docker behind a proxy in
  `howto/use-a-proxy`, `dnf downgrade` and snapshot.debian.org in `howto/hold-or-downgrade-a-package`.
- **Linux certifications**: prices, versions and dates in `guides/linux-certifications`. Look at them once a year.
- The story in challenge 903 (a script that deleted the files of its users) is told from memory.

## Decisions

Each of these is possible, but costs money, moderation or time every week.

| Idea | What it would bring | What it needs |
|---|---|---|
| A tutor that answers questions about the learner's own terminal | Help when the three hints aren't enough | An API key and a budget, limits for each visitor, a change to the privacy page |
| Accounts | Progress on several devices without a file | A login service, a database with personal data, a change to the privacy page |
| Translations | Readers who don't read English well | A person per language who checks it, and tests of the translated examples |
| A place to talk | Answers from other learners | Moderation |
| More programs in the machine (`git`, `vim`, `python3`) | Exercises for them, and examples that run | A larger download for everybody, or a second image that only some exercises load |
| Certificates that others can check | Something to show an employer | Accounts, or signed links |

## Tell people about it

- A short post with one good example each: Hacker News ("Show HN"), r/bash, r/linux4noobs, r/commandline, Lobsters. The point that nobody else has: a
  real Linux in the browser, without an account, also offline.
- Teachers and bootcamps: `guides/for-teachers` is written for them.
- Lists such as awesome-bash and awesome-shell take pull requests.
