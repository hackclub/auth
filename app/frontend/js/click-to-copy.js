async function copy(el, event) {
  if (el.getAttribute('href') === '#') event.preventDefault();

  try {
    await navigator.clipboard.writeText(el.getAttribute('data-copy-to-clipboard'));
  } catch (err) {
    console.error('Failed to copy text: ', err);
    return;
  }

  if (el.hasAttribute('aria-label')) {
    const previous = el.getAttribute('aria-label');
    el.setAttribute('aria-label', 'copied!');
    setTimeout(() => el.setAttribute('aria-label', previous), 2000);
  }

  const label = el.dataset.copiedLabel;
  if (label) {
    const target = el.dataset.copyFeedback ? document.querySelector(el.dataset.copyFeedback) : el;
    target.dataset.copyOriginal ??= target.textContent;
    target.textContent = label;
    setTimeout(() => { target.textContent = target.dataset.copyOriginal; }, 2000);
  }
}

document.addEventListener('click', (event) => {
  const el = event.target instanceof Element ? event.target.closest('[data-copy-to-clipboard]') : null;
  if (el) copy(el, event);
});
