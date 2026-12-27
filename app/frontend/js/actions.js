// stands in for inline on* attributes, which the content security policy won't allow

function on(type, selector, handler) {
  document.addEventListener(type, (event) => {
    const el = event.target instanceof Element ? event.target.closest(selector) : null;
    if (el) handler(el, event);
  });
}

on('click', '[data-sidebar-toggle]', (el) => {
  const id = el.dataset.sidebarToggle;
  document.getElementById(id)?.classList.toggle('mobile-open');
  document.querySelector(`[data-sidebar-overlay="${id}"]`)?.classList.toggle('active');
});

on('click', '[data-rotate]', (el) => {
  const img = document.getElementById(el.dataset.rotate);
  const degrees = (Number(img.dataset.rotation) || 0) + 90;
  img.dataset.rotation = degrees;
  img.style.transform = `rotate(${degrees}deg)`;
});

on('click', '[data-open-kbar]', (_el, event) => {
  event.preventDefault();
  window.openKbar?.();
});

on('click', '[data-open-hints]', () => window.openHints?.());

on('click', '[data-press-key]', (el) => {
  document.dispatchEvent(new KeyboardEvent('keydown', { key: el.dataset.pressKey, bubbles: true }));
});

on('click', '[data-history-back]', (_el, event) => {
  event.preventDefault();
  history.back();
});

on('click', '[data-href]', (el) => {
  const url = new URL(el.dataset.href, window.location.href);
  if (url.protocol === 'http:' || url.protocol === 'https:') window.location.href = url;
});
on('click', '[data-focus]', (el) => document.getElementById(el.dataset.focus)?.focus());
on('click', '[data-print]', () => window.print());

on('change', '[data-submit-on-change]', (el) => el.form.submit());

on('change', '[data-form-action]', (el) => {
  el.form.action = el.dataset.formAction.replace('__VALUE__', encodeURIComponent(el.value));
});

function imageLoaded(img) {
  document.getElementById(img.dataset.loader).style.display = 'none';
  document.getElementById(img.dataset.reveal).style.display = 'block';
}

function imageFailed(img) {
  document.getElementById(img.dataset.loader).textContent = 'error loading image';
}

// load and error don't bubble, only capture
document.addEventListener('load', (event) => {
  if (event.target.matches?.('img[data-loader]')) imageLoaded(event.target);
}, true);
document.addEventListener('error', (event) => {
  if (event.target.matches?.('img[data-loader]')) imageFailed(event.target);
}, true);

// images can finish before this module runs
document.querySelectorAll('img[data-loader]').forEach((img) => {
  if (!img.complete) return;
  if (img.naturalWidth) imageLoaded(img);
  else imageFailed(img);
});
