const puppeteer = require('puppeteer-core');
const path = require('path');

(async () => {
  const browser = await puppeteer.launch({
    executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    headless: 'new',
    args: ['--no-sandbox']
  });
  const page = await browser.newPage();
  await page.setViewport({ width: 412, height: 915 });
  page.on('console', msg => console.log('PAGE LOG:', msg.text()));

  console.log('1. Loading login screen...');
  await page.goto('http://localhost:5050/#/login', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 2000));

  // Enable semantics
  await page.evaluate(() => {
    const el = document.querySelector('flt-semantics-placeholder');
    if (el) {
      el.dispatchEvent(new MouseEvent('click', { bubbles: true }));
      el.focus();
    }
  });
  await new Promise(r => setTimeout(r, 1500));

  const inputs = await page.$$('input');
  if (inputs.length > 0) {
    await inputs[0].focus();
    await inputs[0].type('01833025822');
    console.log('2. Entered 01833025822');
    await new Promise(r => setTimeout(r, 500));

    const buttons = await page.$$('[role="button"]');
    for (const b of buttons) {
      const label = await page.evaluate(el => el.getAttribute('aria-label') || el.innerText, b);
      if (label && label.toLowerCase().includes('verification code')) {
        await b.click();
        console.log('3. Clicked Send Verification Code');
        break;
      }
    }

    await new Promise(r => setTimeout(r, 3500));

    // Now on OTP Screen!
    console.log('4. Finding OTP screen elements...');
    const otpButtons = await page.$$('[role="button"]');
    let fillClicked = false;
    for (const b of otpButtons) {
      const label = await page.evaluate(el => el.getAttribute('aria-label') || el.innerText, b);
      console.log('OTP Button:', label);
      if (label && label.toLowerCase().includes('fill')) {
        await b.click();
        console.log('5. Clicked Fill button!');
        fillClicked = true;
        break;
      }
    }

    await new Promise(r => setTimeout(r, 1000));

    // Click "Verify & Enter Game"
    const verifyButtons = await page.$$('[role="button"]');
    for (const b of verifyButtons) {
      const label = await page.evaluate(el => el.getAttribute('aria-label') || el.innerText, b);
      if (label && (label.toLowerCase().includes('verify') || label.toLowerCase().includes('enter game'))) {
        await b.click();
        console.log('6. Clicked Verify & Enter Game!');
        break;
      }
    }

    await new Promise(r => setTimeout(r, 4500));
    console.log('7. Final URL after login:', page.url());

    const brainDir = 'C:\\Users\\admin\\.gemini\\antigravity\\brain\\2cef76a5-4558-44ae-956f-2d2a1485c4ed';
    await page.screenshot({ path: path.join(brainDir, 'authenticated_home_screen.png') });
    console.log('8. Saved authenticated_home_screen.png');
  }

  await browser.close();
})();
