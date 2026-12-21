/**
 * Визуальное сравнение экранов с макетами: npm run visual [-- id ...]
 *
 * 1. Собирает веб-версию приложения и поднимает её на локальном порту.
 * 2. Снимает каждый экран в Chromium в размере телефона (390x844, @2x).
 * 3. Сравнивает снимок с макетом через pixelmatch и пишет отчёт в visual-report/.
 */
import { Buffer } from 'node:buffer';
import { spawnSync } from 'node:child_process';
import { mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import pixelmatch from 'pixelmatch';
import { chromium } from 'playwright';
import { PNG } from 'pngjs';

import { screens, viewport, zones } from './screens.mjs';

const SCALE = 2;
const WIDTH = viewport.width * SCALE;
const HEIGHT = viewport.height * SCALE;
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const mockupsDir = path.join(root, 'docs/design/references');
const reportDir = path.join(root, 'visual-report');

const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.ttf': 'font/ttf',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
};

function buildWeb(outputDir) {
  const cli = path.join(root, 'node_modules/expo/bin/cli');
  const result = spawnSync(
    process.execPath,
    [cli, 'export', '--platform', 'web', '--output-dir', outputDir],
    { cwd: root, encoding: 'utf8', env: { ...process.env, CI: '1' } },
  );
  if (result.status !== 0) {
    throw new Error(`Не удалось собрать веб-версию:\n${result.stdout}\n${result.stderr}`);
  }
}

/** Раздаёт собранное приложение; неизвестные адреса отдают index.html, как в SPA. */
async function serve(dir) {
  const server = createServer(async (request, response) => {
    const { pathname } = new URL(request.url, 'http://localhost');
    let file = path.join(dir, path.normalize(decodeURIComponent(pathname)));
    if (!path.extname(file)) file = path.join(dir, 'index.html');
    try {
      const body = await readFile(file);
      response.writeHead(200, {
        'content-type': mime[path.extname(file)] ?? 'application/octet-stream',
      });
      response.end(body);
    } catch {
      response.writeHead(404).end();
    }
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  return { server, url: `http://127.0.0.1:${server.address().port}` };
}

async function capture(context, baseUrl, screen) {
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', (error) => errors.push(error.message));
  await page.goto(baseUrl + screen.route);
  await page.getByRole('tab').first().waitFor();
  await page.evaluate(() => document.fonts.ready);
  const image = await page.screenshot({ animations: 'disabled' });
  await page.close();
  if (errors.length > 0) throw new Error(`${screen.route}: ${errors.join('; ')}`);
  return image;
}

/** Приводит макет к размеру снимка: вырезает экран из рамки и масштабирует. */
async function normalizeMockup(page, screen) {
  const file = path.join(mockupsDir, screen.mockup);
  const type = mime[path.extname(file)];
  const source = `data:${type};base64,${(await readFile(file)).toString('base64')}`;
  const dataUrl = await page.evaluate(
    async ({ source, crop, width, height }) => {
      const image = new Image();
      image.src = source;
      await image.decode();
      const area = crop ?? { x: 0, y: 0, width: image.width, height: image.height };
      const canvas = document.createElement('canvas');
      canvas.width = width;
      canvas.height = height;
      const context = canvas.getContext('2d');
      context.imageSmoothingQuality = 'high';
      context.drawImage(image, area.x, area.y, area.width, area.height, 0, 0, width, height);
      return canvas.toDataURL('image/png');
    },
    { source, crop: screen.crop, width: WIDTH, height: HEIGHT },
  );
  return Buffer.from(dataUrl.split(',')[1], 'base64');
}

function compare(actualPng, mockupPng, ignore = []) {
  const actual = PNG.sync.read(actualPng);
  const mockup = PNG.sync.read(mockupPng);
  const options = { threshold: 0.1 };

  // Маска: 255 у отличающихся пикселей, 0 у совпавших.
  const mask = new PNG({ width: WIDTH, height: HEIGHT });
  pixelmatch(actual.data, mockup.data, mask.data, WIDTH, HEIGHT, { ...options, diffMask: true });
  const diff = new PNG({ width: WIDTH, height: HEIGHT });
  pixelmatch(actual.data, mockup.data, diff.data, WIDTH, HEIGHT, { ...options, alpha: 0.25 });

  const ignored = new Uint8Array(WIDTH * HEIGHT);
  for (const area of ignore) {
    for (let y = area.y * SCALE; y < (area.y + area.height) * SCALE; y++) {
      const start = y * WIDTH + area.x * SCALE;
      ignored.fill(1, start, start + area.width * SCALE);
    }
  }

  const match = (from, to) => {
    let total = 0;
    let different = 0;
    for (let i = from * SCALE * WIDTH; i < to * SCALE * WIDTH; i++) {
      if (ignored[i]) continue;
      total++;
      if (mask.data[i * 4 + 3] > 0) different++;
    }
    return Math.round((1 - different / total) * 1000) / 10;
  };

  return {
    diff: PNG.sync.write(diff),
    score: {
      total: match(0, viewport.height),
      ...Object.fromEntries(Object.entries(zones).map(([name, [a, b]]) => [name, match(a, b)])),
    },
  };
}

const percent = (value) => (value === undefined ? '' : `${value.toFixed(1)}%`);

function renderMarkdown(results) {
  const rows = results.map(({ title, status, score }) =>
    [title, status, score?.total, score?.header, score?.content, score?.navigation]
      .map((cell) => (typeof cell === 'number' ? percent(cell) : (cell ?? '')))
      .join(' | '),
  );
  return [
    '# Сравнение с макетами',
    '',
    '| Экран | Статус | Совпадение | Шапка | Контент | Навигация |',
    '|---|---|---|---|---|---|',
    ...rows.map((row) => `| ${row} |`),
    '',
  ].join('\n');
}

function renderHtml(results) {
  const figure = (src, caption) =>
    src ? `<figure><img src="${src}" alt="${caption}"><figcaption>${caption}</figcaption></figure>` : '';
  const sections = results
    .filter((result) => result.files.actual)
    .map(
      ({ id, title, status, score, files }) => `
  <section id="s-${id}">
    <h2>${title}</h2>
    <p>${
      score
        ? `Совпадение <b>${percent(score.total)}</b>: шапка ${percent(score.header)}, ` +
          `контент ${percent(score.content)}, навигация ${percent(score.navigation)}`
        : status
    }</p>
    <div class="row">${figure(files.actual, 'Приложение')}${figure(files.mockup, 'Макет')}${figure(files.diff, 'Отличия')}</div>
  </section>`,
    )
    .join('');
  const pending = results.filter((result) => !result.files.actual).map((result) => result.title);
  return `<!DOCTYPE html>
<html lang="ru"><head><meta charset="utf-8"><title>LLG: сравнение с макетами</title>
<style>
  body { margin: 24px; background: #0e1015; color: #f2f2f7; font: 15px/1.5 system-ui, sans-serif; }
  section { width: max-content; padding: 16px; }
  h2 { margin: 0; color: #f2c26b; }
  .row { display: flex; gap: 16px; }
  figure { margin: 0; }
  img { display: block; width: 390px; border: 1px solid #33353b; }
  figcaption { padding-top: 6px; color: #a0a2ae; text-align: center; }
</style></head>
<body><h1>Сравнение с макетами</h1>${sections}
${pending.length > 0 ? `<p>Ещё не свёрстаны: ${pending.join(', ')}.</p>` : ''}
</body></html>
`;
}

async function main() {
  const ids = process.argv.slice(2);
  const unknown = ids.filter((id) => !screens.some((screen) => screen.id === id));
  if (unknown.length > 0) {
    throw new Error(
      `Нет таких экранов: ${unknown.join(', ')}. Есть: ${screens.map((s) => s.id).join(', ')}`,
    );
  }
  const selected = ids.length > 0 ? screens.filter((screen) => ids.includes(screen.id)) : screens;

  await rm(reportDir, { recursive: true, force: true });
  await mkdir(reportDir, { recursive: true });
  const webDir = await mkdtemp(path.join(tmpdir(), 'llg-web-'));

  let server;
  let browser;
  try {
    console.log('Собираю веб-версию…');
    buildWeb(webDir);
    const served = await serve(webDir);
    server = served.server;
    browser = await chromium.launch();
    const context = await browser.newContext({
      viewport,
      deviceScaleFactor: SCALE,
      isMobile: true,
      hasTouch: true,
      locale: 'ru-RU',
      colorScheme: 'dark',
    });
    const canvasPage = await context.newPage();

    const results = [];
    for (const screen of selected) {
      const { id, title } = screen;
      const files = {};
      const save = async (kind, data) => {
        files[kind] = `${id}-${kind}.png`;
        await writeFile(path.join(reportDir, files[kind]), data);
      };
      if (!screen.route) {
        results.push({ id, title, status: 'не свёрстан', files });
        continue;
      }
      const actual = await capture(context, served.url, screen);
      await save('actual', actual);
      if (!screen.mockup) {
        results.push({ id, title, status: 'нет макета', files });
        continue;
      }
      const mockup = await normalizeMockup(canvasPage, screen);
      const { diff, score } = compare(actual, mockup, screen.ignore);
      await save('mockup', mockup);
      await save('diff', diff);
      results.push({ id, title, status: 'сравнён', score, files });
    }

    const markdown = renderMarkdown(results);
    await writeFile(path.join(reportDir, 'report.json'), JSON.stringify(results, null, 2));
    await writeFile(path.join(reportDir, 'report.md'), markdown);
    await writeFile(path.join(reportDir, 'index.html'), renderHtml(results));

    // Одна картинка «приложение, макет, отличия» на экран, чтобы вставлять в PR.
    await canvasPage.setViewportSize({ width: 1300, height: 1000 });
    await canvasPage.goto(`file://${path.join(reportDir, 'index.html')}`);
    for (const { id, files } of results) {
      if (!files.actual) continue;
      await canvasPage
        .locator(`#s-${id}`)
        .screenshot({ path: path.join(reportDir, `${id}-compare.png`), scale: 'css' });
    }

    console.log(`\n${markdown}\nОтчёт: ${path.join(reportDir, 'index.html')}`);
  } finally {
    await browser?.close();
    server?.close();
    await rm(webDir, { recursive: true, force: true });
  }
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
