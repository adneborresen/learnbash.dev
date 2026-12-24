# learnbash.dev

Learn Bash and Linux in a real Linux system that runs entirely in your browser (the
[v86](https://github.com/copy/v86) x86 emulator + a small Alpine Linux with GNU tools):

- a **course** from the first command to running servers and writing dependable scripts
  (the plan: [docs/curriculum.md](docs/curriculum.md)),
- **practice**: drills, scripts to write and broken machines to repair,
- a **reference** (commands, Bash syntax, error messages), **guides** and short answers to
  everyday questions (**How do I …?**), whose examples run on the page,
- **tools**: a playground that also finds common mistakes in scripts, a command explainer that
  warns before damage, a chmod calculator, a crontab explainer, a tester for regular expressions, a quiz, a test that finds
  the right part to start with, and a search that knows the words people use.

No account, no ads, and it works offline.

Tests in the same Linux system prove every exercise's solution and wrong attempts, every example
with a Run button, and every quiz answer. What can't run there (systemd, disks, firewalls, other
systems) was tried elsewhere or comes from documentation; the pages say so, and
[docs/next-steps.md](docs/next-steps.md) lists what still needs a real device or an expert. To write
content, see [docs/authoring.md](docs/authoring.md).

## Requirements

- Node.js 24+
- Docker (builds the 32-bit Linux image)

## Commands

```sh
npm ci
npm run build:vm    # build kernel + root filesystem, boot once, save the VM snapshot
npm test            # boot the snapshot: environment, engine, every exercise, example and quiz answer
                    # (hours on one computer; CI deals it out. One exercise: npm test --
                    # tests/challenges.test.ts -t look-around)
npm run check:content  # validate the exercises, documents and quiz questions
npm run todo-review    # list statements marked for expert review
npm run feedback       # learner feedback from the live site (see below)
npm run stats          # how far learners get: anonymous counts per challenge (see below)
npm run lint        # shellcheck all guest scripts
npm run typecheck
npm run dev         # site at http://localhost:5173/ (engine playground: /dev/engine.html)
npm run build       # production build into dist/
npm run test:e2e    # build, then play challenges in Chromium, Firefox and WebKit
                    # (first time: npx playwright install chromium firefox webkit)
sh scripts/collect-sources.sh  # source code of every package in the image (GPL); CI publishes it
```

Build outputs land in `build/`: `build/image/` (kernel, initramfs, `packages.txt`) and
`build/state/` (`state.bin.zst` snapshot + `manifest.json` describing what it was built from).

## How it fits together

- `image/` – Dockerfile and files copied into the guest (init, guest agent, checker helpers).
  The learner's shell runs on serial port 0 (shown in the page with xterm.js); a root-only
  agent on serial port 1 runs challenge setup and check scripts.
- `image/vm-config.json` – RAM size and kernel command line, shared by every consumer of the
  snapshot (a snapshot only restores with identical settings).
- `src/engine/` – the engine: `vm-session.ts` (restore/setup/check/reset, shared by the website and
  the Node tests), `browser-vm.ts` (lazy-loads v86 + the snapshot), `terminal-view.ts` (xterm.js +
  mobile key bar), `agent-client.ts` (guest agent protocol).
- `index.html` (landing), `challenge.html`, `doc.html`, `practice/`, `reference/`, `guides/`,
  `howto/`, `playground/`, `explain/`, `chmod/`, `cron/`, `regex/`, `prompt/`, `quiz/`, `start/`,
  `progress/`, `licenses/`, `privacy/`, `404.html`, `src/pages/` – the pages. The build writes
  one page per exercise from `challenge.html` and one per document from `doc.html`. The licenses
  page is generated from the image's package list.
- `scripts/vite-plugin-*.ts` – what the build adds: header and footer, exercises, documents, quiz,
  search index, metadata, licenses, and the service worker (`scripts/service-worker.js`).
- `public/_headers` – caching and security headers (Cloudflare Pages format).
- `functions/` – server code (Cloudflare Pages Functions): `/api/feedback` saves learner
  feedback and `/api/usage` anonymous counts of what happens on challenge pages
  (`src/feedback/`), in a Cloudflare D1 database bound as `FEEDBACK_DB`.
- `src/site/` – shared styles, URLs, progress (saved in the browser's localStorage), and the
  logic of the tools: explainer (`explain.ts`, `explain-warnings.ts`; one line about commands without a page in `explain-commands.ts`, words such as `git commit` in `explain-tools.ts`), common mistakes in scripts (`script-hints.ts`), search
  (`search-rank.ts`), highlighting, permissions, cron, regular expressions, prompts, quiz. It needs no
  browser, so `tests/tools.test.ts`, `tests/regex.test.ts`, `tests/prompt.test.ts` and
  `tests/script-hints.test.ts` cover it.
- `dev/` – developer pages (engine playground).
- `docs/` – how to write content (`authoring.md`), the plans of the course, the practice exercises
  and the documents, what still needs a person or a decision (`next-steps.md`), and measurements from the first prototype
  (`spike-results.md`).
- `scripts/` – build scripts and the Node VM harness. `server-lab.sh` starts an emulated Ubuntu server, to try what
  the pages say about systemd, disks and firewalls.
- `challenges/` and `practice/` – the exercises, one folder each (see docs/authoring.md).
- `content/` – the reference, the guides, the how-to answers, the quiz questions and the questions of
  the placement test.
- `tests/` – tests that run against the real VM snapshot, including every challenge's
  solution and wrong attempts, every example in a document and every quiz answer. `e2e/` – browser tests of the built site (Playwright).

## Feedback and usage counts

The exercise pages send two kinds of data to the site's server code (`functions/api/`,
logic in `src/feedback/`), which keeps them in the Cloudflare D1 database
`learnbash-feedback` (bound to the Pages project as `FEEDBACK_DB`). The server creates the
tables when the first data arrives. What learners are told about this is on the privacy page
(`privacy/index.html`); keep the two in step.

| Table | Filled by | What's in it |
|---|---|---|
| `feedback` | `POST /api/feedback`: a 👍/👎 after solving (with an optional comment), "Something wrong or confusing?", and reports from reference pages (`commands/grep` instead of a challenge) | One row per message: time, challenge, kind (`rating`, `comment` or `problem`), rating, text, hints opened, last Check result, phone/computer. Nothing about the sender (the column `sender`, from an earlier version, is empty) |
| `senders` | `POST /api/feedback` | Per day, a hash of the date and the IP address (of IPv6 its /64) with a count, for the limit of 30 messages per sender per day. Deleted with the first message of a later day |
| `usage` | `POST /api/usage`: `opened`, `downloaded`, `started`, `load-failed`, `start-failed`, `checked`, `solved` (first time in a browser), `hint-1`…`hint-3`, `reset` | Only counts per day, challenge, event and device (`phone`, `computer`, or `bot` for crawlers). No row is about a person |

Both endpoints only accept requests from the site's own pages (the `Origin` header), and only
names of pages that exist.

To read them, wrangler must be logged in to the Cloudflare account that has the database:
run `npx wrangler login` once per computer (the commands say so when it's missing).

```sh
npm run stats              # per challenge, in course order, for the last 7 days: opened (and on
                           # phones), Linux started / failed to load, Check pressed, solved,
                           # solved % of opened, hint 1 and hint 3 opened, resets.
                           # Then, for phones and for computers: where getting Linux running
                           # stops. Last: how many pages crawlers opened
npm run stats -- 30        # the same for the last 30 days
npm run feedback           # 👍/👎 and problem reports per challenge, then the latest 30 messages
npm run feedback -- 100    # ... the latest 100 messages
```

How to read the stats: a sudden drop in "solved %" marks a challenge where people get stuck;
many "hint 3" means it's too hard or unclear. Counts aren't people: reloading a page counts as
another "opened".

Getting Linux running is counted in three steps per visit: `opened`, `downloaded` (the large
download has arrived), `started`. The second table shows, for phones and for computers, where
visits stop:

- "left during download" and "stopped while starting" ended between two steps without an
  error. The tab was closed, or, while starting on a phone, the browser ran out of memory and
  threw the page away.
- "download failed" (`load-failed`) and "start failed" (`start-failed`) are errors the page
  saw. The first table's "load failed" adds the two per challenge.

Crawlers (search engines and other automated browsers) open every page and run its scripts,
often as a phone. The server recognises them by their User-Agent, which isn't stored, and
counts them under the device `bot`, left out of both tables. Older counts include crawlers,
often as phones, and have no `downloaded` step; `npm run stats` prints the day each of the
two was first counted.

Both commands run SQL through `scripts/lib/d1.ts`. To try them against a local database
(for example the one `wrangler pages dev dist --d1=FEEDBACK_DB` creates), set
`FEEDBACK_WRANGLER_ARGS`, e.g. `FEEDBACK_WRANGLER_ARGS="--local --config my-wrangler.toml"`.
You can also query the database directly in the Cloudflare dashboard (D1, Console), e.g.
`SELECT * FROM feedback ORDER BY id DESC LIMIT 20`.
