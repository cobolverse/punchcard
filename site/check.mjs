// node site/check.mjs _site (see harness.mjs)
import { check } from "./harness.mjs";

await check(process.argv[2] || "_site", async (page, name, assert) => {
  const holes = () => page.locator("#card .holes rect").count();
  await page.locator("#keys").fill("A1.");
  assert.equal(await holes(), 2 + 1 + 3);
  await page.locator("#keys").fill("{0}");
  assert.equal(await holes(), 1);
  assert.match(await page.locator("#odd").textContent(), /no key for \{ \}/);
  assert.match(await page.locator("#after").textContent(), /\$339,335\.56/);
  await page.selectOption("#year", "1999");
  assert.match(await page.locator("#log .warn").textContent(), /We fixed this once/);
  await page.selectOption("#raise", "0");
  assert.match(await page.locator("#after").textContent(), /\$325,501\.74/);
  await page.selectOption("#prog", "broken");
  assert.match(await page.locator("#log").textContent(), /resubmit your deck/);
  assert.match(await page.locator("#rc").textContent(), /failed/);
  await page.selectOption("#prog", "payroll");
  await page.locator("#keys").fill('           DISPLAY "HELLO FROM THE 80 COLUMN CARD".');
});
