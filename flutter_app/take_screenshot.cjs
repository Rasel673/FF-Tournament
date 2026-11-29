const puppeteer = require('puppeteer-core');
const path = require('path');
const fs = require('fs');

(async () => {
  const tempDir = path.join(__dirname, 'temp_chrome_profile_' + Date.now());
  fs.mkdirSync(tempDir, { recursive: true });

  try {
    const browser = await puppeteer.launch({
      executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
      headless: 'new',
      userDataDir: tempDir,
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-gpu',
        '--remote-debugging-port=0'
      ]
    });

    const page = await browser.newPage();
    await page.setViewport({
      width: 412,
      height: 915,
      isMobile: true,
      hasTouch: true,
      deviceScaleFactor: 2.5
    });

    console.log('Navigating to http://localhost:5050 ...');
    await page.goto('http://localhost:5050', { waitUntil: 'networkidle0', timeout: 35000 });

    console.log('Waiting for Flutter app to render completely...');
    await new Promise(r => setTimeout(r, 6000));

    const screenshotPath = 'C:\\Users\\admin\\.gemini\\antigravity\\brain\\2cef76a5-4558-44ae-956f-2d2a1485c4ed\\mobile_preview.png';
    await page.screenshot({ path: screenshotPath });
    console.log('SUCCESS: Screenshot saved to:', screenshotPath);

    await browser.close();
  } catch (err) {
    console.error('ERROR:', err);
  } finally {
    try {
      fs.rmSync(tempDir, { recursive: true, force: true });
    } catch (_) {}
  }
})();
