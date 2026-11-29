const puppeteer = require('puppeteer-core');
const path = require('path');
const fs = require('fs');

(async () => {
  const tempDir = path.join(__dirname, 'temp_chrome_profile_' + Date.now());
  fs.mkdirSync(tempDir, { recursive: true });

  const brainDir = 'C:\\Users\\admin\\.gemini\\antigravity\\brain\\2cef76a5-4558-44ae-956f-2d2a1485c4ed';

  try {
    const browser = await puppeteer.launch({
      executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
      headless: 'new',
      userDataDir: tempDir,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-gpu', '--remote-debugging-port=0']
    });

    const page = await browser.newPage();
    await page.setViewport({
      width: 412,
      height: 915,
      isMobile: true,
      hasTouch: true,
      deviceScaleFactor: 2.5
    });

    // 1. Register Screen
    console.log('Navigating to Register Screen...');
    await page.goto('http://localhost:5050/#/register', { waitUntil: 'networkidle0', timeout: 30000 });
    await new Promise(r => setTimeout(r, 4000));
    await page.screenshot({ path: path.join(brainDir, 'mobile_register.png') });
    console.log('Captured mobile_register.png');

    // 2. Home Screen
    console.log('Navigating to Home Screen...');
    await page.goto('http://localhost:5050/#/home', { waitUntil: 'networkidle0', timeout: 30000 });
    await new Promise(r => setTimeout(r, 4000));
    await page.screenshot({ path: path.join(brainDir, 'mobile_home.png') });
    console.log('Captured mobile_home.png');

    // 3. Matches Screen
    console.log('Navigating to Matches Screen...');
    await page.goto('http://localhost:5050/#/matches', { waitUntil: 'networkidle0', timeout: 30000 });
    await new Promise(r => setTimeout(r, 4000));
    await page.screenshot({ path: path.join(brainDir, 'mobile_matches.png') });
    console.log('Captured mobile_matches.png');

    // 4. Moderator Hub Screen
    console.log('Navigating to Moderator Hub...');
    await page.goto('http://localhost:5050/#/moderator', { waitUntil: 'networkidle0', timeout: 30000 });
    await new Promise(r => setTimeout(r, 4000));
    await page.screenshot({ path: path.join(brainDir, 'mobile_moderator.png') });
    console.log('Captured mobile_moderator.png');

    await browser.close();
    console.log('ALL SCREENSHOTS CAPTURED SUCCESSFULLY!');
  } catch (err) {
    console.error('ERROR:', err);
  } finally {
    try {
      fs.rmSync(tempDir, { recursive: true, force: true });
    } catch (_) {}
  }
})();
