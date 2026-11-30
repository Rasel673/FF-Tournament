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

    page.on('console', msg => console.log('PAGE LOG:', msg.text()));

    console.log('1. Navigating to Login Screen...');
    await page.goto('http://localhost:5050/#/login', { waitUntil: 'networkidle0', timeout: 35000 });
    await new Promise(r => setTimeout(r, 4000));

    console.log('2. Entering phone number 01833025822 (Demo Moderator)...');
    const inputHandle = await page.$('input');
    if (!inputHandle) {
      throw new Error('No input element found on login screen!');
    }

    await inputHandle.click();
    await inputHandle.type('01833025822');
    await new Promise(r => setTimeout(r, 1000));

    console.log('3. Submitting phone number...');
    await page.keyboard.press('Enter');
    await new Promise(r => setTimeout(r, 5000));

    console.log('4. Capturing OTP Verification Screen...');
    await page.screenshot({ path: path.join(brainDir, 'verified_otp_screen.png') });
    console.log('Saved verified_otp_screen.png');

    await browser.close();
  } catch (err) {
    console.error('TEST ERROR:', err);
  } finally {
    try {
      fs.rmSync(tempDir, { recursive: true, force: true });
    } catch (_) { }
  }
})();

