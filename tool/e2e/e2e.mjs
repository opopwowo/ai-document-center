// 文件中心 — 端對端冒煙測試（真實 Chromium / Playwright）。
//
// 驗證：中文 OCR、掃描按鈕開啟檔案選取器（iOS Safari 手勢 bug 修復）、影像處理、
//       OCR 進度、儲存、文件庫列表、IndexedDB 持久化。
//
// 用法：
//   flutter build web --base-href / --no-web-resources-cdn
//   (cd build/web && python3 -m http.server 8099 &)
//   npm i -D playwright   # 或使用系統已安裝的 playwright
//   node tool/e2e/e2e.mjs
//
// 可用環境變數 BASE_URL 覆寫（預設 http://localhost:8099/）。
import { chromium } from 'playwright';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { tmpdir } from 'node:os';
import fs from 'node:fs';

const HERE = dirname(fileURLToPath(import.meta.url));
const BASE = process.env.BASE_URL || 'http://localhost:8099/';
const IMG = join(HERE, 'nutrition-zh.png');

const log = (...a) => console.log('•', ...a);
let failures = 0;
const check = (cond, msg) => { if (cond) log('PASS:', msg); else { failures++; console.error('FAIL:', msg); } };

const dataUrl = `data:image/png;base64,${fs.readFileSync(IMG).toString('base64')}`;

const browser = await chromium.launch();
// locale 需明確設定，否則 headless Chromium 會讓 Flutter 拋 "Incorrect locale information"。
const context = await browser.newContext({ viewport: { width: 402, height: 860 }, locale: 'zh-TW' });
const page = await context.newPage();
const pageErrors = [];
page.on('pageerror', (e) => { pageErrors.push(e.message); });

async function enableSemantics() {
  for (const sel of ['flt-semantics-placeholder', '[aria-label="Enable accessibility"]']) {
    const el = page.locator(sel).first();
    if (await el.count().catch(() => 0)) await el.click({ force: true, timeout: 3000 }).catch(() => {});
  }
  await page.evaluate(() => {
    const p = document.querySelector('flt-semantics-placeholder');
    if (p) p.dispatchEvent(new MouseEvent('click', { bubbles: true }));
  }).catch(() => {});
}

try {
  log('載入', BASE);
  await page.goto(BASE, { waitUntil: 'load', timeout: 60000 });
  await page.waitForSelector('flt-glass-pane, flutter-view', { timeout: 60000 }).catch(() => {});
  await page.waitForTimeout(3000);

  // 1) 中文 OCR（走 app 的 window.docscanOcr，同源自我託管的 Tesseract.js）。
  log('測試中文 OCR（首次會下載模型）…');
  const ocr = await page.evaluate(async (durl) => {
    const r = await window.docscanOcr(durl, () => {});
    return { text: r.text, confidence: r.confidence };
  }, dataUrl).catch((e) => ({ error: String(e) }));
  if (ocr.error) { check(false, 'OCR 執行（' + ocr.error + '）'); }
  else {
    console.log('---- OCR 辨識文字 ----\n' + ocr.text + '\n----------------------');
    check(/[一-鿿]/.test(ocr.text), 'OCR 辨識出繁體中文字');
    check(/\d/.test(ocr.text), 'OCR 辨識出數字');
    check(/mg/i.test(ocr.text) || /500|600|20/.test(ocr.text), 'OCR 辨識出劑量（mg/數值）');
    check(/維生素|營養|防護|鋅|鈣|成分|地址|電話/.test(ocr.text), 'OCR 辨識出產品/成分關鍵字');
  }

  // 2) UI 流程：掃描 → 檔案選取器 → OCR → 儲存 → 列表 → 持久化。
  log('開啟語意樹並定位「掃描文件」…');
  await enableSemantics();
  await page.waitForTimeout(2000);
  const fab = page.getByText('掃描文件', { exact: true }).first();
  await fab.waitFor({ timeout: 20000 });
  check(true, '首頁顯示「掃描文件」按鈕');

  await fab.click();
  const gallery = page.getByText('從照片選擇', { exact: true }).first();
  await gallery.waitFor({ timeout: 8000 });
  check(true, '點掃描後出現來源選單（bottom sheet）');

  log('點「從照片選擇」，等待檔案選取器（驗證 bug 已修復）…');
  const [chooser] = await Promise.all([
    page.waitForEvent('filechooser', { timeout: 10000 }),
    gallery.click(),
  ]).catch((e) => { check(false, '掃描按鈕開啟檔案選取器（' + e.message + '）'); return [null]; });

  if (chooser) {
    check(true, '★ 掃描按鈕成功開啟檔案選取器（iOS Safari 手勢 bug 已修復）');
    await chooser.setFiles(IMG);
    const saveBtn = page.getByText('儲存文件', { exact: true }).first();
    await saveBtn.waitFor({ timeout: 180000 });
    check(true, 'OCR 完成、預覽頁出現「儲存文件」');
    await saveBtn.click();
    await page.waitForTimeout(2500);
    check(await page.getByText('掃描文件', { exact: true }).first().isVisible({ timeout: 8000 }).catch(() => false), '儲存後回到首頁');
    check((await page.getByText('還沒有文件', { exact: true }).count()) === 0, '首頁不再是空狀態（文件已存入列表）');

    log('重新載入，驗證 IndexedDB 持久化…');
    await page.reload({ waitUntil: 'load' });
    await page.waitForSelector('flt-glass-pane, flutter-view', { timeout: 30000 }).catch(() => {});
    await page.waitForTimeout(3000);
    await enableSemantics();
    await page.waitForTimeout(2000);
    await page.getByText('掃描文件', { exact: true }).first().waitFor({ timeout: 20000 });
    check((await page.getByText('還沒有文件', { exact: true }).count()) === 0, '★ 重新載入後文件仍存在（IndexedDB 持久化）');
  }

  check(pageErrors.length === 0, '無未捕捉的 JS 例外' + (pageErrors.length ? ': ' + pageErrors.join('; ') : ''));
} catch (e) {
  console.error('測試異常中止:', e);
  failures++;
} finally {
  await page.screenshot({ path: join(tmpdir(), 'docscan-e2e.png') }).catch(() => {});
  await browser.close();
}

console.log('\n==== 結果:', failures === 0 ? '全部通過 ✅' : failures + ' 項失敗 ❌', '====');
process.exit(failures === 0 ? 0 : 1);
