import puppeteer from 'puppeteer';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const browser = await puppeteer.launch({ headless: true });

for (let i = 1; i <= 3; i++) {
  const page = await browser.newPage();
  await page.setViewport({ width: 1242, height: 2688, deviceScaleFactor: 1 });
  const filePath = path.join(__dirname, `screenshot${i}.html`);
  await page.goto(`file://${filePath}`, { waitUntil: 'networkidle0', timeout: 10000 });
  await new Promise(r => setTimeout(r, 1000));
  await page.screenshot({ path: path.join(__dirname, `screenshot${i}.png`), fullPage: false });
  await page.close();
  console.log(`screenshot${i}.png ✅`);
}

await browser.close();
