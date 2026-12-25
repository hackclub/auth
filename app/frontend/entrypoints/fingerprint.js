import { hashComponents, loadSources, prepareForSources, sources } from '@fingerprintjs/fingerprintjs';

document.addEventListener('DOMContentLoaded', async () => {
  console.log('[Fingerprint] Script running');
  const fingerprintInput = document.querySelector('#fingerprint');
  const timezoneInput = document.querySelector('#timezone');
  
  console.log('[Fingerprint] Found inputs:', { fingerprintInput, timezoneInput });
  
  if (!fingerprintInput) {
    console.log('[Fingerprint] No fingerprint input found, exiting');
    return;
  }
  
  // Set timezone immediately
  if (timezoneInput) {
    const tz = Intl.DateTimeFormat().resolvedOptions().timeZone;
    timezoneInput.value = tz;
    console.log('[Fingerprint] Set timezone:', tz);
  }
  
  // Load fingerprint
  try {
    console.log('[Fingerprint] Loading FingerprintJS...');
    // domBlockers builds ad-blocker bait from selectors, some with onclick attributes, which the csp rejects
    await prepareForSources();
    const components = await loadSources(sources, { debug: false }, ['domBlockers'])();
    // it only ever ran on android/webkit; everywhere else it hashed as undefined, so desktop ids don't change
    components.domBlockers = { value: undefined, duration: 0 };
    fingerprintInput.value = hashComponents(components);
    console.log('[Fingerprint] Set fingerprint:', fingerprintInput.value);
  } catch (error) {
    console.error('Fingerprint collection failed:', error);
  }
});
