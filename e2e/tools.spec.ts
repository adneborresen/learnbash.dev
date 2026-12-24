// End-to-end: the editor, the documents with their terminal, the playground,
// search, the explainer, the quiz and moving progress. With the real VM.
import { expect, test, type Page } from "@playwright/test";

async function screenText(page: Page) {
  return ((await page.locator("#term .xterm-rows").textContent()) ?? "").replace(/\u00a0/g, " ");
}
const ready = (page: Page) => expect(page.locator("#loading")).toBeHidden({ timeout: 90_000 });

test.beforeEach(async ({ page }) => {
  await page.addInitScript(() => {
    const seen: string[] = ((window as unknown as { cspViolations: string[] }).cspViolations = []);
    document.addEventListener("securitypolicyviolation", (e) => seen.push(`${e.violatedDirective}: ${e.blockedURI}`));
  });
});
test.afterEach(async ({ page }) => {
  const violations = await page.evaluate(() => (window as unknown as { cspViolations?: string[] }).cspViolations ?? []);
  expect(violations, "Content-Security-Policy violations").toEqual([]);
});

test("script challenge: write in the editor, run in the terminal, Check", async ({ page }) => {
  await page.goto("/challenges/greet-by-name/");
  await ready(page);
  const editor = page.getByLabel("Text of welcome.sh");
  await expect(editor).toHaveValue(/#!\/bin\/bash/);
  const check = page.getByRole("button", { name: "Check", exact: true });
  await expect(check).toBeEnabled();

  // A mistake Bash itself can see is shown under the editor.
  await editor.fill('#!/bin/bash\nif true; then\n  echo "Welcome, $1!"\n');
  await expect(page.locator(".file-problem")).toContainText(/line \d+: syntax error/);
  await expect(page.locator(".file-problem a")).toHaveAttribute("href", "/errors/unexpected-end-of-file/");

  // Typed character by character: Enter keeps the indentation, Tab indents.
  await editor.fill("#!/bin/bash\n");
  await editor.press("Control+End");
  await editor.pressSequentially("if [[ $# -lt 2 ]]; then\nexit 1\n");
  await editor.press("Shift+Tab");
  await editor.pressSequentially('fi\necho "Welcome, $1! Your order ships to $2."');
  await expect(editor).toHaveValue('#!/bin/bash\nif [[ $# -lt 2 ]]; then\n  exit 1\nfi\necho "Welcome, $1! Your order ships to $2."');
  await expect(page.locator(".file-status")).toHaveText("Saved");
  await expect(page.locator(".file-problem")).toBeHidden();

  // The terminal sees the same file, and the editor what the terminal does to it.
  await page.locator("#term").click();
  await page.keyboard.type("./welcome.sh Priya Lisbon\n");
  await expect.poll(() => screenText(page)).toContain("Welcome, Priya! Your order ships to Lisbon.");
  await page.keyboard.type("echo '# checked' >> welcome.sh\n");
  await expect(editor).toHaveValue(/# checked\n$/);
  await check.click();
  await expect(page.locator("#feedback")).toHaveClass(/pass/);
  await page.getByText("Compare with our solution").click();
  await expect(page.locator("#solution")).toContainText("Your order ships to $2.");

  // A new visit starts with the original script, but the work isn't lost.
  await page.reload();
  await ready(page);
  await expect(editor).not.toHaveValue(/\$2/);
  await page.getByRole("button", { name: "Put it back" }).click();
  await expect(editor).toHaveValue(/ships to \$2/);
  await expect(page.locator(".file-status")).toHaveText("Saved");
});

test("the editor can be left with the keyboard", async ({ page }) => {
  await page.goto("/challenges/greet-by-name/");
  await ready(page);
  const editor = page.getByLabel("Text of welcome.sh");
  await expect(editor).toBeEnabled();
  await editor.focus();
  await page.keyboard.press("Tab");
  await expect(editor).toBeFocused();
  await page.keyboard.press("Escape");
  await page.keyboard.press("Tab");
  await expect(editor).not.toBeFocused();
});

test("the terminal can be left, or skipped, with the keyboard", async ({ page }) => {
  await page.goto("/challenges/look-around/");
  await ready(page);
  await page.locator("#term").click();
  await page.keyboard.press("Shift+Tab");
  const screenReader = page.getByRole("button", { name: /screen reader/ });
  await expect(screenReader).toBeFocused();
  await expect(page.getByText("Shift+Tab leaves the terminal.")).toBeVisible();
  await page.keyboard.press("Space");
  await expect(screenReader).toHaveAttribute("aria-pressed", "true");
  await page.keyboard.press("Shift+Tab");
  await page.keyboard.press("Enter"); // Skip the terminal
  await page.keyboard.press("Tab");
  await expect(page.getByLabel("Name of the file")).toBeFocused();
});

test("Ctrl+W in the terminal doesn't close the page without asking", async ({ page }) => {
  await page.goto("/playground/");
  await ready(page);
  await page.locator("#term").click();
  const asked = page.waitForEvent("dialog");
  await page.keyboard.down("Control"); // The browser keeps the W to itself.
  await page.close({ runBeforeUnload: true });
  const dialog = await asked;
  expect(dialog.type()).toBe("beforeunload");
  await dialog.dismiss();
  await page.keyboard.up("Control");
});

test("documents: examples can be copied", async ({ page, context, browserName }) => {
  test.skip(browserName !== "chromium", "only Chromium lets a test read the clipboard");
  await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  await page.goto("/commands/grep/");
  const example = page.locator(".example", { has: page.locator(".run") }).first();
  await example.getByRole("button", { name: "Copy" }).click();
  await expect(example.locator(".copy")).toHaveText("Copied");
  expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(await example.locator(".run").getAttribute("data-run"));
});

test("documents: Run types the example into a terminal on the page", async ({ page }) => {
  await page.goto("/commands/grep/");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("grep");
  await expect(page.locator("#drawer")).toBeHidden();
  await page.getByRole("button", { name: "Run" }).first().click();
  await expect(page.locator("#drawer")).toBeVisible();
  await ready(page);
  await expect.poll(() => screenText(page)).toContain("card refused");

  // Something is still running: Run says so instead of typing into it.
  await page.locator("#term").click();
  await page.keyboard.type("cat\n");
  await page.waitForTimeout(500);
  await page.getByRole("button", { name: "Run" }).nth(1).click();
  await expect(page.locator("#drawer-note")).toContainText("“cat” is still running");
  await page.locator("#term").click();
  await page.keyboard.press("Control+c");
  await page.getByRole("button", { name: "Run" }).nth(1).click();
  await expect.poll(() => screenText(page)).toContain("5:09:02");

  await page.getByRole("button", { name: "Start over" }).click();
  await expect.poll(() => screenText(page)).not.toContain("5:09:02");
  await page.getByRole("button", { name: "Close" }).click();
  await expect(page.locator("#drawer")).toBeHidden();
});

test("documents have their text and links without JavaScript", async ({ browser }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto("/syntax/pipe/");
  await expect(page.getByRole("heading", { level: 1 })).toContainText("Pipe");
  await expect(page.locator("article")).toContainText("A pipe takes what the command on its left prints");
  await page.goto("/reference/");
  await expect(page.locator('a[href="/commands/grep/"]')).toBeVisible();
  await context.close();
});

/** The page's clipboard, readable for the test in every browser. "Blocked": copying fails. */
async function fakeClipboard(page: Page) {
  await page.addInitScript(() => {
    const w = window as unknown as { copied: string; clipboardBlocked?: boolean };
    w.copied = "";
    const writeText = async (text: string) => {
      if (w.clipboardBlocked) throw new Error("blocked");
      w.copied = text;
    };
    Object.defineProperty(navigator, "clipboard", { value: { writeText } });
  });
  return { copied: () => page.evaluate(() => (window as unknown as { copied: string }).copied) };
}

test("playground: run a script, share it as a link, open that link", async ({ page, browser }) => {
  const clipboard = await fakeClipboard(page);
  await page.goto("/playground/");
  await ready(page);
  const editor = page.getByLabel("Text of script.sh");
  await expect(editor).toHaveValue(/Hello/);
  await editor.fill('echo "the answer is $((6 * 7))"\n');
  await page.getByRole("button", { name: "Run", exact: true }).click();
  await expect.poll(() => screenText(page)).toContain("the answer is 42");
  await page.getByRole("button", { name: "Copy link to this script" }).click();
  await expect.poll(clipboard.copied).toMatch(/\/playground\/#script=[\w-]+$/);
  // Not in the address bar: a reload would show this text instead of what's written after it.
  await expect(page).toHaveURL(/\/playground\/$/);

  const other = await browser.newContext();
  const page2 = await other.newPage();
  await page2.goto(await clipboard.copied());
  await expect(page2.locator("#shared")).toBeVisible({ timeout: 90_000 });
  await expect(page2.getByLabel("Text of script.sh")).toHaveValue('echo "the answer is $((6 * 7))"\n');
  expect(await page2.locator("#term .xterm-rows").textContent()).not.toContain("42"); // only when asked
  await other.close();

  await page.locator("#example").selectOption({ label: "Busiest visitors in a log" });
  await expect(editor).toHaveValue(/sort -rn/);
  await page.getByRole("button", { name: "Run", exact: true }).click();
  await expect.poll(() => screenText(page)).toMatch(/\d+ 10\.0\.\d\.\d+/);

  // No link that couldn't be opened.
  await editor.fill(`# ${"too long for a link ".repeat(2600)}`);
  await page.getByRole("button", { name: "Copy link to this script" }).click();
  await expect(page.locator("#playground-status")).toContainText("too long for a link");
});

test("playground: look for mistakes in a script", async ({ page }) => {
  await page.goto("/playground/");
  await ready(page);
  const editor = page.getByLabel("Text of script.sh");
  await expect(editor).toHaveValue(/Hello/);
  const look = page.getByRole("button", { name: "Look for mistakes" });
  await look.click();
  await expect(page.locator("#hints-title")).toHaveText("No common mistakes found.");

  await editor.fill('#!/bin/bash\ncount=3\nfor i in {1..$count}; do\n  cp $1 "copy $i.txt"\ndone\necho "$cuont copies"\n');
  await expect(page.locator("#hints")).toBeHidden(); // they were about the text before
  await look.click();
  await expect(page.locator("#hints-title")).toHaveText("3 things to look at");
  await expect(page.locator("#hints-title")).toBeFocused();
  await expect(page.locator("#hints-list li")).toContainText([/Line 3.*\{1\.\.\$n\}/, /Line 4.*Write "\$1"/, /Line 6.*Do you mean \$count/]);
  // The number of the line leads there.
  await page.getByRole("button", { name: "Go to line 6" }).click();
  await expect(editor).toBeFocused();
  await expect(page.locator(".code-numbers mark")).toHaveText("6");
  expect(await editor.evaluate((t: HTMLTextAreaElement) => t.value.slice(t.selectionStart))).toBe('echo "$cuont copies"\n');
  // Typing there doesn't replace the line.
  await page.keyboard.type(": ");
  await expect(editor).toHaveValue(/^: echo "\$cuont copies"$/m);
  await expect(page.locator(".code-numbers mark")).toHaveCount(0);

  // A command changes the file: the numbers of the lines aren't right any more.
  await look.click();
  await expect(page.locator("#hints")).toBeVisible();
  await expect(page.locator(".file-status")).toHaveText("Saved");
  await page.locator("#term").click();
  await page.keyboard.type("sed -i 2,4d script.sh\n");
  await expect(editor).not.toHaveValue(/count=3/);
  await expect(page.locator("#hints")).toBeHidden();
});

test("playground: the learner's own script survives examples, links and reloads", async ({ page }) => {
  await fakeClipboard(page);
  await page.goto("/playground/");
  await ready(page);
  const editor = page.getByLabel("Text of script.sh");
  const putBack = page.getByRole("button", { name: "Put it back" });
  await expect(editor).toHaveValue(/Hello/);
  await editor.fill('echo "my own script"\n');

  await page.locator("#example").selectOption({ label: "Busiest visitors in a log" });
  await expect(editor).toHaveValue(/sort -rn/);
  await putBack.click();
  await expect(editor).toHaveValue('echo "my own script"\n');

  // Where copying is blocked, the link is in the address bar, until the text changes.
  await page.evaluate(() => void ((window as unknown as { clipboardBlocked: boolean }).clipboardBlocked = true));
  await page.getByRole("button", { name: "Copy link to this script" }).click();
  await expect(page).toHaveURL(/#script=[\w-]+$/);
  const link = page.url();
  await editor.press("Control+End");
  await editor.pressSequentially("echo more");
  await expect(page).toHaveURL(/\/playground\/$/);

  // A shared script takes its place, and it can be put back.
  await page.goto("about:blank");
  await page.goto(link);
  await expect(page.locator("#shared")).toBeVisible({ timeout: 90_000 });
  await expect(editor).toHaveValue('echo "my own script"\n');
  await putBack.click();
  await expect(editor).toHaveValue('echo "my own script"\necho more');
});

test("playground: Run doesn't type into a script that is still running", async ({ page }) => {
  await page.goto("/playground/");
  await ready(page);
  const editor = page.getByLabel("Text of script.sh");
  await expect(editor).toHaveValue(/Hello/);
  await editor.fill('read -r -p "Your name: " name\necho "Hello, $name."\n');
  await page.locator("#term").click();
  await page.keyboard.type("echo half typed"); // Run takes its place
  await page.getByRole("button", { name: "Run", exact: true }).click();
  await expect.poll(() => screenText(page)).toMatch(/bash \/home\/learner\/script\.sh\s*Your name:/);
  await page.getByRole("button", { name: "Run", exact: true }).click();
  await expect(page.locator("#playground-status")).toContainText("script.sh");
  await page.locator("#term").click();
  await page.keyboard.type("Ada\n");
  await expect.poll(() => screenText(page)).toContain("Hello, Ada.");
});

test("playground: Run runs what is in the editor, from any folder, or nothing", async ({ page }) => {
  await page.goto("/playground/");
  await ready(page);
  const editor = page.getByLabel("Text of script.sh");
  const run = page.getByRole("button", { name: "Run", exact: true });
  const type = async (line: string) => {
    await page.locator("#term").click();
    await page.keyboard.type(`${line}\n`);
  };
  await expect(editor).toHaveValue(/Hello/);

  // Another script with the same name in the folder the learner is in.
  await type("mkdir other && cd other && echo 'echo wrong''-script' > script.sh");
  await expect.poll(() => screenText(page)).toContain("other$");
  await editor.fill('echo "first"-version\n');
  await run.click();
  await expect.poll(() => screenText(page)).toContain("first-version");

  // It can't be saved: the old text must not run in its place.
  await type("clear; chmod a-w ../script.sh; echo locked");
  await expect.poll(() => screenText(page)).toMatch(/locked\s*learner/);
  await editor.fill('echo "second"-version\n');
  await run.click();
  await expect(page.locator("#playground-status")).toHaveText(/couldn't be saved: .*Permission denied\. It wasn't run/);
  await expect(run).toBeEnabled();
  expect(await screenText(page)).not.toMatch(/bash \/home|first-version/);
  await type("chmod u+w ../script.sh; echo un''locked");
  await expect.poll(() => screenText(page)).toContain("unlocked");
  await run.click();
  await expect.poll(() => screenText(page)).toContain("second-version");
  await expect(page.locator("#playground-status")).toHaveText("");

  // A command has written the file behind the editor's back: the editor shows it before it runs.
  // (The quotes in the middle: the word is on the screen only once it's printed, not when it's typed.)
  await type("clear; (sleep 3; echo 'echo \"third\"-version' > ../script.sh; echo writ''ten) &");
  await expect.poll(() => screenText(page)).toContain("written");
  await expect(editor).toHaveValue(/second/);
  await run.click();
  await expect.poll(() => screenText(page)).toContain("third-version");
  await expect(editor).toHaveValue(/third/);
  expect(await screenText(page)).not.toContain("wrong-script");
});

test("playground: neither a command nor Reset takes what was written", async ({ page }) => {
  await page.goto("/playground/");
  await ready(page);
  const editor = page.getByLabel("Text of script.sh");
  await expect(editor).toHaveValue(/Hello/);
  const mine = "#!/bin/bash\n# an hour of work\necho mine\n";
  await editor.fill(mine);
  await expect(page.locator(".file-status")).toHaveText("Saved");
  await page.locator("#term").click();
  await page.keyboard.type("echo 'echo other' > script.sh\n");
  await expect(editor).toHaveValue("echo other\n");
  await page.getByRole("button", { name: "Put it back" }).click();
  await expect(editor).toHaveValue(mine);

  // Typed while the machine starts again.
  await page.locator("#reset").click();
  await page.locator("#reset").click();
  await editor.press("Control+End");
  await editor.pressSequentially("echo typed-later");
  await expect(page.locator("#reset")).toBeEnabled({ timeout: 60_000 });
  await expect(editor).toHaveValue(`${mine}echo typed-later`);
  await expect(page.locator(".file-problem")).toBeHidden();
  await page.getByRole("button", { name: "Run", exact: true }).click();
  await expect.poll(() => screenText(page)).toMatch(/mine\s*typed-later/);
});

test("Check says so when the editor's text can't be saved", async ({ page }) => {
  await page.goto("/challenges/greet-by-name/");
  await ready(page);
  const editor = page.getByLabel("Text of welcome.sh");
  const feedback = page.locator("#feedback");
  await expect(editor).toHaveValue(/#!\/bin\/bash/);
  await page.locator("#term").click();
  await page.keyboard.type("chmod a-w welcome.sh; echo locked\n");
  await expect.poll(() => screenText(page)).toMatch(/locked\s*learner/);
  await editor.fill('#!/bin/bash\n[[ $# -ge 2 ]] || exit 1\necho "Welcome, $1! Your order ships to $2."\n');
  const check = page.getByRole("button", { name: "Check", exact: true });
  await check.click();
  await expect(feedback).toHaveText(/welcome\.sh couldn't be saved: .*Nothing was checked/);
  await page.locator("#term").click();
  await page.keyboard.type("chmod u+w welcome.sh; echo un''locked\n");
  await expect.poll(() => screenText(page)).toContain("unlocked");
  await check.click();
  await expect(feedback).toHaveClass(/pass/);
});

test("the terminal gets the keyboard once the editor's text is on the machine", async ({ page }) => {
  await page.goto("/challenges/greet-by-name/");
  await ready(page);
  const editor = page.getByLabel("Text of welcome.sh");
  await expect(editor).toHaveValue(/#!\/bin\/bash/);
  for (const word of ["first", "second"]) {
    await editor.fill(`#!/bin/bash\necho "${word} version"\n`);
    await page.locator("#term").click();
    await page.keyboard.type("bash welcome.sh\n");
    await expect.poll(() => screenText(page)).toContain(`${word} version`);
  }
  expect((await screenText(page)).match(/first version/g)).toHaveLength(1);
});

test("the editor keeps Windows line endings", async ({ page }) => {
  await page.goto("/practice/script-wont-start/");
  await ready(page);
  const editor = page.getByLabel("Text of low-stock.sh");
  await expect(editor).toHaveValue(/#!\/bin\/bash/);
  const count = "clear; echo \"lines $(wc -l < low-stock.sh), CR $(grep -c $'\\r' low-stock.sh)\"\n";
  await editor.press("Control+End");
  await editor.pressSequentially("# a note");
  await expect(page.locator(".file-status")).toHaveText("Saved");
  await page.locator("#term").click();
  await page.keyboard.type(count);
  await expect.poll(() => screenText(page)).toMatch(/lines (\d+), CR \1\D/);

  // Repaired in one line only: the editor doesn't undo that.
  await page.keyboard.type("sed -i '1s/\\r$//' low-stock.sh\n");
  await page.waitForTimeout(1500);
  await editor.press("Control+End");
  await editor.pressSequentially("# and another");
  await expect(page.locator(".file-status")).toHaveText("Saved");
  await page.locator("#term").click();
  await page.keyboard.type("clear; head -n 1 low-stock.sh | od -c | head -n 1\n");
  await expect.poll(() => screenText(page)).toMatch(/b\s+a\s+s\s+h\s+\\n/);
});

test("documents: Run runs every line once, whatever the terminal is doing", async ({ page }) => {
  await page.goto("/commands/chown/");
  const run = page.locator(".example .run");
  // Pressed again and again while Linux is loading.
  await run.first().click();
  await run.nth(1).click();
  await expect(run.nth(1)).toBeDisabled();
  await ready(page);
  // sudo throws away what was typed before it started.
  await expect.poll(() => screenText(page)).toMatch(/ada learner \d+ .*prices\.txt/);
  await expect.poll(() => screenText(page)).toContain("ada shopteam prices.txt");
  await expect(run.nth(1)).toBeEnabled();

  // A quote that was never closed: the example must not become part of the text.
  await page.getByRole("button", { name: "Start over" }).click();
  await expect.poll(() => screenText(page)).not.toContain("shopteam");
  await page.locator("#term").click();
  await page.keyboard.type("echo 'never closed\n");
  await expect.poll(() => screenText(page)).toMatch(/> *$/);
  await run.nth(1).click();
  await expect.poll(() => screenText(page)).toContain("ada shopteam prices.txt");

  // A question of Bash's own read: the example isn't the answer.
  await page.locator("#term").click();
  await page.keyboard.type("clear; read -r name\n");
  await expect.poll(() => screenText(page)).not.toContain("shopteam");
  await run.nth(1).click();
  await expect(page.locator("#drawer-note")).toContainText("may be waiting for an answer");
  await page.locator("#term").click();
  await page.keyboard.type("Ada\n");
  await run.nth(1).click();
  await expect.poll(() => screenText(page)).toContain("ada shopteam prices.txt");
  await expect(page.locator("#drawer-note")).toBeEmpty();
});

test("search: opened with /, finds pages, Enter goes there", async ({ page }) => {
  await page.goto("/");
  await page.keyboard.press("/");
  const box = page.getByRole("combobox", { name: /Search/ });
  await expect(box).toBeFocused();
  await box.fill("not found");
  await expect(page.getByRole("option").first()).toContainText("command not found");
  await box.fill("chmd");
  await expect(page.getByRole("option").first()).toContainText("chmod");
  await expect(page.locator(".search-note")).toHaveText("Results for “chmod”, not for “chmd”.");
  await box.fill("grep");
  await expect(page.getByRole("option").first()).toContainText("grep");
  await expect(page.locator(".search-note")).toBeEmpty();
  await page.keyboard.press("Enter");
  await expect(page).toHaveURL(/\/commands\/grep\/$/);
  // A command line is looked for as it stands, and the page says nothing else.
  await page.keyboard.press("/");
  await box.fill("grep -r passwrd");
  await expect(page.getByRole("option").nth(1)).toContainText("grep -r passwrd");
  await expect(page.locator(".search-note")).toBeEmpty();
  // A result on this same page closes the search.
  await page.goto("/guides/glossary/");
  await page.keyboard.press("/");
  await box.fill("kernel");
  await expect(page.getByRole("option").first()).toHaveAttribute("href", /^\/guides\/glossary\/#/);
  await page.keyboard.press("Enter");
  await expect(page).toHaveURL(/\/guides\/glossary\/#/);
  await expect(page.locator("dialog.search")).toBeHidden();
  // "/" in a text field is just a slash.
  await page.goto("/explain/");
  await page.locator("#command").click();
  await page.keyboard.type("ls /");
  await expect(page.locator("dialog.search")).toHaveCount(0);
});

test("search: says so when it can't be loaded", async ({ page }) => {
  await page.route("**/assets/search*", (route) => route.abort());
  await page.goto("/guides/");
  await page.getByRole("button", { name: /Search/ }).first().click();
  await expect(page.getByRole("dialog")).toContainText("The search couldn't be loaded");
  await page.getByRole("button", { name: "OK" }).click();
  await expect(page.getByRole("dialog")).toHaveCount(0);
});

test("explain: every part of a command line, and a link to it", async ({ page }) => {
  await page.goto("/explain/");
  await page.locator("#command").fill("grep -in 'card' app.log > found.txt");
  await page.getByRole("button", { name: "Explain", exact: true }).click();
  const list = page.locator("#explanation dl");
  await expect(list).toContainText("Show each line's number");
  await expect(list).toContainText("Writes the output to found.txt");
  await page.reload();
  await expect(list).toContainText("Writes the output to found.txt");
  await page.getByRole("link", { name: "for f in *.jpeg" }).click();
  await expect(list).toContainText("Each time, f has the next value.");
  await page.goto("/explain/#" + encodeURIComponent("curl -fsSL https://get.example.com | sudo bash"));
  await expect(page.locator(".warning.danger")).toContainText("Save it to a file and read it first");
});

test("where should I start: ends after two misses, with a part to start with", async ({ page }) => {
  await page.goto("/start/");
  const card = page.locator("#start-card");
  await expect(card).toContainText("Question 1 of up to 16");
  await card.locator("button", { hasText: /^old\s*plan\.txt$/ }).click();
  await expect(card.locator(".verdict")).toHaveText("✔ Right");
  for (const n of [2, 3]) {
    await card.getByRole("button", { name: "Next question" }).click();
    await expect(card).toContainText(`Question ${n} of up to 16`);
    await card.getByRole("button", { name: "I don't know" }).click();
  }
  await card.getByRole("button", { name: "See where to start" }).click();
  await expect(card.getByRole("heading")).toHaveText("Start with Part 2: Investigate an incident");
  await expect(card.locator("li")).toHaveText(["Part 1: Find your way and work with files"]);
  await expect(card.locator(".cta a").first()).toHaveAttribute("href", /^\/challenges\/[a-z-]+\/$/);
});

test("chmod calculator: number, letters and boxes belong together", async ({ page }) => {
  await page.goto("/chmod/#755");
  await expect(page.getByLabel("As letters")).toHaveValue("rwxr-xr-x");
  await expect(page.locator("#mode-command")).toHaveText("chmod 755 FILE");
  await page.getByRole("checkbox", { name: "Everyone else: read" }).uncheck();
  await page.getByRole("checkbox", { name: "Everyone else: run or enter" }).uncheck();
  await expect(page.getByLabel("As a number")).toHaveValue("750");
  await expect(page.locator("#meaning")).toContainText("Everyone else may do nothing with it.");
  await page.getByLabel("As letters").fill("drwxrwxrwx");
  await expect(page.getByLabel("It is a")).toHaveValue("folder");
  await expect(page.locator("#mode-command")).toHaveText("chmod 777 FOLDER");
  await expect(page.locator("#meaning .warning")).toContainText("may delete the files in it");
  await page.getByLabel("As a number").fill("99");
  await page.getByLabel("As a number").blur();
  await expect(page.locator("#mode-problem")).toContainText('"99" isn\'t possible');
  await page.getByRole("link", { name: "1777" }).click();
  await expect(page.locator("#mode-command")).toHaveText("chmod 1777 FOLDER");
});

test("the terminal of a page: open while Linux is loading, closed when it's closed", async ({ page }) => {
  await page.goto("/commands/grep/");
  await page.getByRole("button", { name: "Run" }).first().click();
  await page.getByRole("button", { name: "Close" }).click();
  await page.getByRole("button", { name: "Run" }).nth(1).click();
  await expect(page.locator("#drawer")).toBeVisible({ timeout: 1000 });
  await page.getByRole("button", { name: "Close" }).click();
  await expect(page.getByRole("button", { name: "Run" }).nth(1)).toBeEnabled({ timeout: 90_000 });
  await expect(page.locator("#drawer")).toBeHidden();

  await page.reload();
  await page.getByRole("button", { name: "Open a terminal" }).click();
  await expect(page.locator("#drawer textarea")).toBeFocused({ timeout: 90_000 });
});

test("prompt builder: parts, colours and the lines for ~/.bashrc", async ({ page }) => {
  await page.goto("/prompt/");
  await page.getByLabel("Your shell").selectOption("bash");
  await expect(page.locator("#prompt-code")).toHaveText(/^PS1='.*\\\$ '$/);
  await page.getByRole("button", { name: "With Git" }).click();
  await expect(page.locator("#preview")).toContainText("~/projects/shop (main) $ cat old.txt");
  await expect(page.locator("#preview")).toContainText("[1] ~/projects/shop (main) $");
  await expect(page.locator("#prompt-code")).toContainText("git branch --show-current");

  await page.getByRole("button", { name: "Part 1, Exit status after a failure: remove" }).click();
  await expect(page.getByRole("button", { name: "Part 1, Folder, whole path: remove" })).toBeFocused();
  await page.getByLabel("One more part").selectOption("text");
  await page.getByRole("button", { name: "Add" }).click();
  await page.keyboard.type("go> ");
  await page.getByLabel("Part 6, Text: colour").selectOption("magenta");
  await page.getByRole("button", { name: "Part 6, Text: move up" }).click();
  await expect(page.getByRole("button", { name: "Part 5, Text: move up" })).toBeFocused();
  await expect(page.locator("#preview")).toContainText("(main) $go>  cat old.txt");
  await expect(page.locator("#prompt-code")).toContainText("\\$\\[\\e[0;35m\\]go> \\[\\e[0m\\] '");

  // The address holds it, and the machine shows it.
  await page.reload();
  await expect(page.locator("#preview")).toContainText("(main) $go>  cat old.txt");
  await page.getByRole("button", { name: "Try it in a terminal" }).click();
  await ready(page);
  await expect.poll(() => screenText(page)).toContain("~ $go>");
  // Another try works from any folder.
  await page.keyboard.type("cd /etc\n");
  await page.getByRole("button", { name: "Short" }).click();
  await page.getByRole("button", { name: "Try it in a terminal" }).click();
  await expect.poll(() => screenText(page)).toMatch(/prompt\.shetc \$/);
  await page.getByRole("button", { name: "Close" }).click();
  await expect(page.getByRole("button", { name: "Try it in a terminal" })).toBeFocused();

  await page.getByLabel("Your shell").selectOption("zsh");
  await expect(page.locator("#file")).toHaveText("~/.zshrc");
  await expect(page.locator("#prompt-code")).toHaveText(/^PROMPT=/);
  await page.goto("/prompt/#zsh:text=%24%28x%29%20");
  await expect(page.locator("#prompt-code")).toHaveText("setopt PROMPT_SUBST\nPROMPT='\\$(x) '");
});

test("cron: a line in words, its next times and its mistakes", async ({ page }) => {
  await page.goto("/cron/#" + encodeURIComponent("0 3 * * * tar -czf b-$(date +%F).tgz site"));
  await expect(page.locator(".when")).toHaveText("At 03:00 every day.");
  await expect(page.locator(".next-runs li")).toHaveCount(5);
  await expect(page.locator("#cron-result .timer")).toHaveText("OnCalendar=*-*-* 03:00:00");
  await expect(page.locator("#cron-result .warning")).toContainText("Write \\%");
  await page.getByLabel("Crontab line").fill("0 25 * * *");
  await expect(page.locator("#cron-result")).toHaveText(/The hour goes from 0 to 23/);
  await page.getByRole("link", { name: "*/5 * * * *" }).click();
  await expect(page.locator(".when")).toHaveText("Every 5 minutes.");
  // The command explainer recognises such a line, too.
  await page.goto("/explain/#" + encodeURIComponent("0 3 * * * tar -czf b.tgz site"));
  await expect(page.locator("#explanation")).toContainText("This is a line for a crontab. When it runs: At 03:00 every day.");
  await expect(page.locator("#explanation dt").first()).toHaveText("tar");
});

test("regular expressions: what a pattern finds, its parts and its mistakes", async ({ page }) => {
  await page.goto("/explain/#" + encodeURIComponent("grep -oE '#[0-9a-f]{3,6}' style.css"));
  await page.getByRole("link", { name: "Try this pattern" }).click();
  await expect(page.getByLabel("Regular expression")).toHaveValue("#[0-9a-f]{3,6}");
  await expect(page.locator("#found")).toHaveText("1 of 8 lines match, in 2 places.");
  await expect(page.locator("#lines mark")).toHaveText(["#0af", "#ff8800"]);
  await expect(page.locator("#parts dd").nth(1)).toHaveText("A digit from 0 to 9 or a small letter from a to f, 3 to 6 times");

  await page.getByLabel("Text to look through").fill("on 04/05/2026\nand no date");
  await page.getByLabel("Regular expression").fill("([0-9]+)/([0-9]+)/([0-9]+)");
  await expect(page.locator("#groups tbody td")).toHaveText(["04/05/2026", "04", "05", "2026"]);
  await page.getByLabel("Replace with").fill("\\3-\\2-\\1");
  await expect(page.locator("#replaced-lines .line").first()).toHaveText("on 2026-05-04");
  await expect(page.locator("#commands pre").nth(2)).toHaveText("sed -E 's/([0-9]+)\\/([0-9]+)\\/([0-9]+)/\\3-\\2-\\1/g' file.txt");
  await page.getByLabel("Replace with").fill("\\4");
  await expect(page.locator("#replacement-problem")).toContainText("only 3 pairs");

  // The link holds the pattern and the text. One of the examples keeps the text.
  await page.getByRole("button", { name: "Copy link" }).click();
  await page.goto("about:blank");
  await page.goBack();
  await expect(page.getByLabel("Text to look through")).toHaveValue("on 04/05/2026\nand no date");
  await page.getByRole("link", { name: "[0-9]+", exact: true }).click();
  await expect(page.locator("#found")).toHaveText("1 of 2 lines match, in 3 places.");

  await page.getByLabel("Regular expression").fill("\\d+");
  await expect(page.locator("#found")).toHaveText("1 of 2 lines match, in 2 places.");
  await expect(page.locator("#warnings")).toContainText("Write [0-9].");
  await page.getByLabel("Regular expression").fill("([0-9]+");
  await expect(page.locator("#regex-problem")).toContainText("( is never closed");
  // The same example once more, although the address already has it.
  await page.getByRole("link", { name: "[0-9]+", exact: true }).click();
  await expect(page.getByLabel("Regular expression")).toHaveValue("[0-9]+");
  await expect(page.locator("#regex-problem")).toBeEmpty();

  // In brackets, sed's / can't have a backslash: another sign takes its place.
  await page.getByLabel("Regular expression").fill("^[^/]*/");
  await page.getByLabel("Replace with").fill("");
  await expect(page.locator("#commands pre").nth(2)).toHaveText("sed -E 's|^[^/]*/||g' file.txt");

  // Too many possibilities: the page gives up, and stays usable.
  await page.getByLabel("Text to look through").fill("ab ".repeat(20_000));
  await page.getByLabel("Regular expression").fill("(a|b| )*(a|b| )*x");
  await expect(page.locator("#found")).toContainText("can't say whether a line matches", { timeout: 15_000 });
  await page.getByLabel("Regular expression").fill("b a");
  await expect(page.locator("#found")).toHaveText("1 of 1 line matches, in 19999 places.", { timeout: 15_000 });
});

test("quiz: answers are explained and remembered", async ({ page }) => {
  await page.goto("/quiz/");
  await expect(page.locator("#quiz-progress")).toContainText("0 of");
  const options = page.locator(".quiz-options button");
  await options.first().click();
  await expect(page.locator(".verdict")).toBeVisible();
  await expect(page.locator(".quiz-options .right")).toHaveCount(1);
  const right = await page.locator(".verdict").textContent();
  await page.getByRole("button", { name: "Next question →" }).click();
  await expect(page.locator(".verdict")).toHaveCount(0);
  await page.reload();
  await expect(page.locator("#quiz-progress")).toContainText(right?.includes("✔") ? "1 of" : "0 of");
});

test("quiz: after Back, the question and the count belong to the topic in the box", async ({ page, browserName }) => {
  await page.goto("/quiz/");
  const box = page.locator("#quiz-topic");
  const count = page.locator("#quiz-progress");
  const chosen = "Tests and decisions";
  const ofAll = await count.textContent();
  await box.selectOption(chosen);
  const ofChosen = await count.textContent();
  expect(ofChosen).not.toBe(ofAll);
  await page.goto("/guides/");
  await page.goBack();
  // Chromium fills in the box again. Firefox and WebKit don't when they load the page anew: all topics, then.
  if (browserName === "chromium") await expect(box).toHaveValue(chosen);
  const topic = await box.inputValue();
  await expect(count).toHaveText((topic === "" ? ofAll : ofChosen)!);
  if (topic !== "") await expect(page.locator("#quiz-card")).toContainText(topic);
});

test("progress: moves to another browser with a file, and can be deleted", async ({ page, browser }) => {
  await page.goto("/progress/");
  await page.evaluate(() => localStorage.setItem("learnbash:progress:v1", JSON.stringify({ solved: { "look-around": "2026-01-01T00:00:00Z" }, hints: {} })));
  await page.reload();
  await expect(page.locator(".stat").first()).toContainText("1 of");
  const download = page.waitForEvent("download");
  await page.getByRole("button", { name: "Save as a file" }).click();
  const file = await (await download).path();

  const other = await browser.newContext();
  const page2 = await other.newPage();
  await page2.goto("/progress/");
  await expect(page2.locator(".stat").first()).toContainText("0 of");
  await page2.locator("#import").setInputFiles(file);
  await expect(page2.locator("#move-status")).toContainText("1 solved exercise");
  await expect(page2.locator(".stat").first()).toContainText("1 of");
  await other.close();

  await page.locator("#forget").click();
  await page.locator("#forget").click();
  await expect(page.locator(".stat").first()).toContainText("0 of");
  expect(await page.evaluate(() => Object.keys(localStorage).filter((k) => k.startsWith("learnbash:")))).toEqual([]);
});

test.describe("offline", () => {
  test.use({ serviceWorkers: "allow" });
  test.skip(({ browserName }) => browserName !== "chromium", "only Chromium can take a page with a service worker offline in tests");

  test("pages and Linux work without a connection once opened, or saved", async ({ page, context }) => {
    await page.goto("/challenges/look-around/");
    await ready(page);
    // The first visit installs the service worker; the second goes through it.
    await page.waitForFunction(() => navigator.serviceWorker.controller !== null);
    await page.reload();
    await ready(page);
    await context.setOffline(true);
    await page.reload();
    await ready(page);
    await expect.poll(() => screenText(page)).toContain("learner@learnbash:~$");
    await page.goto("/commands/grep/");
    await expect(page.getByRole("heading", { name: "You're offline" })).toBeVisible();

    await context.setOffline(false);
    await page.goto("/progress/");
    await page.getByRole("button", { name: "Save for offline use" }).click();
    await expect(page.locator("#offline-status")).toContainText("Saved.", { timeout: 60_000 });
    await context.setOffline(true);
    await page.goto("/commands/grep/");
    await page.getByRole("button", { name: "Run" }).first().click();
    await ready(page);
    await expect.poll(() => screenText(page)).toContain("card refused");
    await context.setOffline(false);

    // Deleted, and the page says so.
    await page.goto("/progress/");
    await expect(page.locator("#offline-status")).toContainText("Saved.");
    await page.locator("#forget").click();
    await page.locator("#forget").click();
    await expect(page.locator("#offline-status")).toHaveText("");
    await expect(page.locator("#save-offline")).toBeEnabled();
    expect(await page.evaluate(() => caches.has("learnbash-saved"))).toBe(false);
  });
});

test("pages don't jump while their scripts draw them", async ({ page, browserName }) => {
  test.skip(browserName !== "chromium", "only Chromium measures it");
  await page.addInitScript(() => {
    const w = window as unknown as { jumps: number };
    w.jumps = 0;
    new PerformanceObserver((list) => list.getEntries().forEach((e) => (w.jumps += (e as unknown as { value: number }).value))).observe({ type: "layout-shift", buffered: true });
  });
  for (const url of ["/explain/#ls%20-la", "/prompt/", "/progress/", "/quiz/", "/cron/", "/chmod/", "/start/", "/practice/"]) {
    await page.goto(url);
    await expect(page.locator(".site-footer")).toBeVisible();
    await expect(page.locator("body")).not.toHaveClass(/drawing/);
    await page.waitForTimeout(300);
    expect(await page.evaluate(() => (window as unknown as { jumps: number }).jumps), url).toBeLessThan(0.02);
    await page.goto("about:blank");
  }
});

for (const url of ["/", "/practice/", "/reference/", "/guides/", "/howto/", "/playground/", "/explain/#ls%20-la%20%7C%20grep%20x", "/chmod/", "/cron/", "/regex/", "/prompt/", "/quiz/", "/start/", "/progress/", "/commands/grep/", "/challenges/greet-by-name/"]) {
  test(`phone: ${url} fits without sideways scrolling`, async ({ page }) => {
    await page.setViewportSize({ width: 360, height: 740 });
    await page.goto(url);
    await page.waitForTimeout(300);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(0);
  });
}

test("a mistake on a reference page can be reported", async ({ page }) => {
  let sent: unknown;
  await page.route("/api/feedback", async (route) => {
    sent = route.request().postDataJSON();
    await route.fulfill({ status: 204 });
  });
  await page.goto("/commands/grep/");
  await page.getByText("Something wrong or missing on this page?").click();
  await page.getByLabel("What should we correct or add?").fill("Please explain -w.");
  await page.locator("#report-form").getByRole("button", { name: "Send" }).click();
  await expect(page.locator("#report-status")).toHaveText("Thanks! Your feedback was sent.");
  expect(sent).toEqual({ challenge: "commands/grep", kind: "problem", comment: "Please explain -w.", device: "computer", website: "" });
});
