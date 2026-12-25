import "../js/alpine.js";
import "../js/lightswitch.js";
import "../js/click-to-copy";
import "../js/data-confirm.js";
import "../js/actions.js";
import "../js/revoker-adapter-fields.js";
import "../js/otp-input.js";
import "../js/persona-verify.js";
import "../js/camera-capture.js";

import htmx from "htmx.org"
window.htmx = htmx
htmx.config.inlineScriptNonce = document.querySelector('meta[name="csp-nonce"]')?.content ?? ''

// Add CSRF token to all HTMX requests
document.addEventListener('htmx:configRequest', (event) => {
  const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content;
  if (csrfToken) {
    event.detail.headers['X-CSRF-Token'] = csrfToken;
  }
});

// Copy error ID to clipboard
function copyErrorId(element) {
  const errorId = element.dataset.errorId;
  const feedback = element.nextElementSibling || element.parentElement.querySelector('.copy-feedback');

  navigator.clipboard.writeText(errorId).then(() => {
    if (feedback) {
      feedback.hidden = false;
      setTimeout(() => { feedback.hidden = true; }, 2000);
    }
  }).catch(err => {
    console.error('Failed to copy:', err);
  });
}

document.addEventListener('click', function(e) {
  const element = e.target.closest('[data-error-id]');
  if (element) copyErrorId(element);
});
