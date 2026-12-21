(() => {
  "use strict";

  /**
   * Extract canonical numeric Jobs.cz vacancy ID from URL.
   */
  function extractJobId(urlStr) {
    if (!urlStr) return null;
    try {
      const u = new URL(urlStr, window.location.origin);
      const match = u.pathname.match(/\/(?:rpd|jof|fp)\/(\d+)/i);
      if (match) return match[1];
      const qId = u.searchParams.get("jobId") || u.searchParams.get("id");
      if (qId && /^\d+$/.test(qId)) return qId;
    } catch (_) {
      const fallback = String(urlStr).match(/\/(?:rpd|jof|fp)\/(\d+)/i);
      if (fallback) return fallback[1];
    }
    return null;
  }

  function normText(el) {
    return (el.innerText || el.textContent || "").replace(/\s+/g, " ").trim().toLowerCase();
  }

  function notifyTabUrl() {
    chrome.runtime.sendMessage({
      type: "TAB_JOB_CHECK",
      url: window.location.href
    }).catch(() => {});
  }

  function sendApplied(jobId) {
    chrome.runtime.sendMessage({
      type: "JOB_APPLIED",
      jobId,
      eventType: "sent",
      url: window.location.href,
      title: document.title || ""
    }).catch(() => {});
  }

  // Capture ONLY clicks on "Odeslat odpověď" (actual application submission)
  document.addEventListener("click", (e) => {
    const target = e.target && e.target.closest ? e.target.closest("button, a, [role='button'], input[type='submit']") : null;
    if (!target) return;

    const txt = normText(target);
    const href = target.getAttribute("href") || "";

    if (txt.includes("odeslat odpověď") || txt.includes("odeslat odpoved")) {
      const jobId = extractJobId(window.location.href) || extractJobId(href);
      if (jobId) sendApplied(jobId);
    }
  }, true);

  // Capture form submission on /jof/<id> application pages
  document.addEventListener("submit", () => {
    const jobId = extractJobId(window.location.href);
    if (jobId && /\/jof\//i.test(window.location.pathname)) {
      sendApplied(jobId);
    }
  }, true);

  // Watch Next.js App Router SPA route transitions
  let lastUrl = window.location.href;
  setInterval(() => {
    if (window.location.href !== lastUrl) {
      lastUrl = window.location.href;
      notifyTabUrl();
    }
  }, 400);

  notifyTabUrl();
})();
