(() => {
  "use strict";

  const SUBMIT_PHRASES = [
    // Czech & Slovak
    "odeslat odpověď",
    "odeslat odpoved",
    "odeslat žádost",
    "odeslat zadost",
    "odeslat životopis",
    "odeslat zivotopis",
    "odeslat přihlášku",
    "odeslat prihlasku",
    "poslat odpověď",
    "poslat odpoved",
    "odoslať odpoveď",
    "odoslat odpoved",
    "odoslať žiadosť",
    // English (LinkedIn, Indeed, Glassdoor, Arc, NoFluffJobs, etc.)
    "submit application",
    "send application",
    "confirm application",
    "complete application",
    "apply for this job",
    "submit your application"
  ];

  function normText(el) {
    return (el.innerText || el.textContent || el.value || "").replace(/\s+/g, " ").trim().toLowerCase();
  }

  function isSubmitButton(el) {
    const txt = normText(el);
    if (!txt) return false;
    for (const phrase of SUBMIT_PHRASES) {
      if (txt.includes(phrase)) return true;
    }
    // Generic "submit" or "apply now" ONLY when inside an application modal or application form
    if ((txt === "submit" || txt === "odeslat" || txt === "apply now") && el.closest("form, [role='dialog']")) {
      const form = el.closest("form");
      if (form && isSearchOrAuthForm(form)) return false;
      return true;
    }
    return false;
  }

  function isSearchOrAuthForm(form) {
    if (!form) return false;
    const role = (form.getAttribute("role") || "").toLowerCase();
    const action = (form.getAttribute("action") || "").toLowerCase();
    const cls = (form.className || "").toLowerCase();
    return (
      role === "search" ||
      /search|login|signin|auth|filter|newsletter/.test(action) ||
      /search|login|auth|filter/.test(cls)
    );
  }

  function notifyTabUrl() {
    chrome.runtime.sendMessage({
      type: "TAB_JOB_CHECK",
      url: window.location.href
    }).catch(() => {});
  }

  function sendApplied(info) {
    if (!info) return;
    chrome.runtime.sendMessage({
      type: "JOB_APPLIED",
      jobKey: info.key,
      portal: info.portal,
      eventType: "sent",
      url: window.location.href,
      title: document.title || ""
    }).catch(() => {});
  }

  // Capture explicit application submission clicks
  document.addEventListener("click", (e) => {
    const target = e.target && e.target.closest ? e.target.closest("button, a, [role='button'], input[type='submit']") : null;
    if (!target) return;

    if (isSubmitButton(target)) {
      const info = window.GIN_PORTALS.extractJobInfo(window.location.href);
      if (info) sendApplied(info);
    }
  }, true);

  // Capture form submission on a valid vacancy page (excluding search/login forms)
  document.addEventListener("submit", (e) => {
    if (isSearchOrAuthForm(e.target)) return;
    const info = window.GIN_PORTALS.extractJobInfo(window.location.href);
    if (info) sendApplied(info);
  }, true);

  // Watch SPA route transitions (Jobs.cz Next.js, LinkedIn, StartupJobs, etc.)
  let lastUrl = window.location.href;
  setInterval(() => {
    if (window.location.href !== lastUrl) {
      lastUrl = window.location.href;
      notifyTabUrl();
    }
  }, 400);

  notifyTabUrl();
})();
