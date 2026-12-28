import { expect, test } from "@playwright/test";

// Learning material must stay available even when the large Linux download
// fails. These checks deliberately run without booting a VM.
test.beforeEach(async ({ context }) => {
  await context.route("**/vm/vm.json", (route) => route.abort());
});

test("a learner can study the command before trying and keep their challenge open", async ({ page }) => {
  await page.goto("/challenges/look-around/");
  const learning = page.locator("#learning");
  await expect(learning).toBeVisible();
  await expect(learning).toContainText("Before you try");
  await expect(learning.locator('a[href="/commands/ls/"]')).toBeVisible();
  await expect(learning.locator('a[href="/commands/pwd/"]')).toBeVisible();
  await expect(page.locator("#solved")).toBeHidden();
  await expect(page.locator("#hint-list li")).toHaveCount(0);

  const answer = page.getByLabel("Name of the file");
  await answer.fill("my draft answer");
  const reference = learning.locator('a[href="/commands/ls/"]');
  const opened = page.waitForEvent("popup");
  await reference.click();
  const lesson = await opened;
  await expect(lesson).toHaveURL(/\/commands\/ls\/$/);
  await expect(lesson.locator("h1")).toContainText("ls");
  await expect(page).toHaveURL(/\/challenges\/look-around\/$/);
  await expect(answer).toHaveValue("my draft answer");
  await expect(page.locator("#hint-list li")).toHaveCount(0);
  await lesson.close();
});

test("new commands and review links fit a narrow screen", async ({ page }) => {
  await page.setViewportSize({ width: 375, height: 812 });
  await page.goto("/challenges/find-your-desk/");
  const learning = page.locator("#learning");
  await expect(learning.locator('a[href="/commands/cd/"]')).toBeVisible();
  await learning.locator("summary").click();
  await expect(learning.locator('a[href="/commands/pwd/"]')).toBeVisible();
  await expect(learning.locator('a[href="/commands/ls/"]')).toBeVisible();
  expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);
});

test("projects keep their additional prerequisites available before solving", async ({ page }) => {
  await page.goto("/challenges/log-report/");
  const learning = page.locator("#learning");
  await expect(learning).toBeVisible();
  await learning.locator("summary").click();
  await expect(learning.locator('a[href="/commands/printf/"]')).toBeVisible();
  await expect(learning.locator('a[href="/commands/awk/"]')).toBeVisible();
  await expect(page.locator("#solved")).toBeHidden();
});

test.describe("learning resources without JavaScript", () => {
  test.use({ javaScriptEnabled: false });

  for (const [path, command] of [
    ["/challenges/look-around/", "ls"],
    ["/practice/sum-a-column/", "awk"],
  ]) {
    test(`${path} includes its resources in the built page`, async ({ page }) => {
      await page.goto(path);
      const learning = page.locator("#learning");
      await expect(learning).toBeVisible();
      await expect(learning.locator(`a[href="/commands/${command}/"]`)).toBeVisible();
      await expect(page.locator("#solved")).toBeHidden();
    });
  }
});
