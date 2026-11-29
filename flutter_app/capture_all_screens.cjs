const puppeteer = require('puppeteer-core');
const path = require('path');

(async () => {
  const brainDir = 'C:\\Users\\admin\\.gemini\\antigravity\\brain\\2cef76a5-4558-44ae-956f-2d2a1485c4ed';
  const browser = await puppeteer.launch({
    executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    headless: 'new',
    args: ['--no-sandbox', '--disable-gpu']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 412, height: 915, isMobile: true, deviceScaleFactor: 2 });

  const failedRequests = [];
  page.on('requestfailed', req => failedRequests.push(`${req.url()} (${req.failure()?.errorText})`));
  page.on('response', res => {
    if (res.status() >= 400 && !res.url().includes('/home') && !res.url().includes('/wallet') && !res.url().includes('/player-history')) {
      failedRequests.push(`HTTP ${res.status()}: ${res.url()}`);
    }
  });

  // 1. Home Screen
  console.log('Capturing Home Screen...');
  await page.goto('http://localhost:5050/#/home', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 3500));
  await page.screenshot({ path: path.join(brainDir, 'db_img_home.png') });

  // 2. Select Mode Screen
  console.log('Capturing Select Mode Screen...');
  await page.goto('http://localhost:5050/#/select-mode', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 3000));
  await page.screenshot({ path: path.join(brainDir, 'db_img_select_mode.png') });

  // 3. Free Fire Matches List Screen
  console.log('Capturing Matches List Screen...');
  await page.goto('http://localhost:5050/#/matches', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 3000));
  await page.screenshot({ path: path.join(brainDir, 'db_img_matches.png') });

  // 4. Match Details (Join the Battle)
  console.log('Capturing Match Details (Join the Battle)...');
  await page.goto('http://localhost:5050/#/matches/1', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 3000));
  await page.screenshot({ path: path.join(brainDir, 'db_img_match_detail.png') });

  // 5. My Matches Screen
  console.log('Capturing My Matches Screen...');
  await page.goto('http://localhost:5050/#/history', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 3000));
  await page.screenshot({ path: path.join(brainDir, 'db_img_my_matches.png') });

  // 6. Notifications Screen
  console.log('Capturing Notifications Screen...');
  await page.goto('http://localhost:5050/#/notifications', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 2500));
  await page.screenshot({ path: path.join(brainDir, 'db_img_notifications.png') });

  console.log('Failed requests:', failedRequests.length ? failedRequests.join('; ') : 'NONE');
  console.log('All DB-image screens captured successfully!');
  await browser.close();
})();
