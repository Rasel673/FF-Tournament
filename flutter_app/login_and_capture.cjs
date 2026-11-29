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

    console.log('Navigating to Login Screen...');
    await page.goto('http://localhost:5050/#/login', { waitUntil: 'networkidle0', timeout: 30000 });
    await new Promise(r => setTimeout(r, 3000));

    // Type phone number 01700000000
    console.log('Entering mobile number 01700000000...');
    // Flutter web renders text fields as input elements in the DOM
    const inputHandle = await page.$('input');
    if (inputHandle) {
      await inputHandle.type('01700000000');
      console.log('Typed phone number into input.');
      await new Promise(r => setTimeout(r, 1000));

      // Press Enter or click the button
      await page.keyboard.press('Enter');
      console.log('Pressed Enter to submit login OTP.');
      await new Promise(r => setTimeout(r, 4000));

      await page.screenshot({ path: path.join(brainDir, 'mobile_otp_step.png') });
      console.log('Captured mobile_otp_step.png');
    }

    await browser.close();
  } catch (err) {
    console.error('ERROR:', err);
  } finally {
    try {
      fs.rmSync(tempDir, { recursive: true, force: true });
    } catch (_) {}
  }
})();
