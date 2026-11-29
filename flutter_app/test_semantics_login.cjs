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

  console.log('Navigating to http://localhost:5050/#/login...');
  await page.goto('http://localhost:5050/#/login', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 2000));

  // Enable semantics
  console.log('Activating semantics...');
  await page.evaluate(() => {
    const el = document.querySelector('flt-semantics-placeholder');
    if (el) {
      el.dispatchEvent(new MouseEvent('click', { bubbles: true }));
      el.focus();
    }
  });
  await new Promise(r => setTimeout(r, 2000));

  const inputs = await page.$$('input');
  console.log('Found inputs count:', inputs.length);
  if (inputs.length > 0) {
    await inputs[0].focus();
    await inputs[0].type('01833025822');
    console.log('Typed 01833025822 into input');
    await new Promise(r => setTimeout(r, 500));

    // Find and click the button
    const buttons = await page.$$('[role="button"]');
    console.log('Found buttons count:', buttons.length);
    for (const b of buttons) {
      const label = await page.evaluate(el => el.getAttribute('aria-label') || el.innerText, b);
      console.log('Button label:', label);
      if (label && label.toLowerCase().includes('verification code')) {
        await b.click();
        console.log('Clicked Send Verification Code button!');
        break;
      }
    }

    await new Promise(r => setTimeout(r, 4000));
    console.log('URL after clicking:', page.url());
    const brainDir = 'C:\\Users\\admin\\.gemini\\antigravity\\brain\\2cef76a5-4558-44ae-956f-2d2a1485c4ed';
    await page.screenshot({ path: path.join(brainDir, 'full_login_semantics_test.png') });
    console.log('Saved full_login_semantics_test.png');
  }

  await browser.close();
})();
