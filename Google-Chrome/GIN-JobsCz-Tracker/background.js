"use strict";

const STORAGE_KEY = "gin_jobs_cz_history_v1";

const ICONS = {
  green: {
    16: "icons/green_16.png",
    48: "icons/green_48.png",
    128: "icons/green_128.png"
  },
  grey: {
    16: "icons/grey_16.png",
    48: "icons/grey_48.png",
    128: "icons/grey_128.png"
  }
};

/**
 * Extract canonical numeric Jobs.cz vacancy ID from URL.
 */
function extractJobId(urlStr) {
  if (!urlStr) return null;
  try {
    const u = new URL(urlStr);
    if (!/(^|\.)jobs\.cz$/i.test(u.hostname)) return null;
    const match = u.pathname.match(/\/(?:rpd|jof|fp)\/(\d+)/i);
    if (match) return match[1];
    const qId = u.searchParams.get("jobId") || u.searchParams.get("id");
    if (qId && /^\d+$/.test(qId)) return qId;
  } catch (_) {}
  return null;
}

/**
 * Format ISO timestamp into DD.MM.YYYY HH:MM.
 */
function formatDateTime(isoStr) {
  if (!isoStr) return "";
  const d = new Date(isoStr);
  if (Number.isNaN(d.getTime())) return isoStr;
  const pad = (n) => String(n).padStart(2, "0");
  return `${pad(d.getDate())}.${pad(d.getMonth() + 1)}.${d.getFullYear()} ${pad(d.getHours())}:${pad(d.getMinutes())}`;
}

async function getHistory() {
  const res = await chrome.storage.local.get([STORAGE_KEY]);
  return res && res[STORAGE_KEY] ? res[STORAGE_KEY] : {};
}

/**
 * Update toolbar icon and tooltip for the given tab.
 * - Grey icon: first visit / not applied yet (or non-vacancy page)
 * - Green checkmark icon: already applied (Odpovědět / Odeslat odpověď clicked)
 */
async function updateTabIcon(tabId, urlStr) {
  if (!tabId || tabId < 0) return;
  const jobId = extractJobId(urlStr);

  if (!jobId) {
    await chrome.action.setIcon({ tabId, path: ICONS.grey });
    await chrome.action.setTitle({ tabId, title: "GIN Jobs.cz Tracker v003 (not a vacancy page)" });
    return;
  }

  const history = await getHistory();
  const rec = history[jobId];

  if (rec) {
    const dt = formatDateTime(rec.sentAt || rec.clickedAt);
    const label = rec.status === "sent" ? "Application sent (Odeslat odpověď)" : "Reply opened (Odpovědět)";
    await chrome.action.setIcon({ tabId, path: ICONS.green });
    await chrome.action.setTitle({
      tabId,
      title: `Applied: ${label}\nDate: ${dt}\nVacancy #${jobId}\n(Click icon to reset)`
    });
  } else {
    await chrome.action.setIcon({ tabId, path: ICONS.grey });
    await chrome.action.setTitle({
      tabId,
      title: `Not applied yet (Vacancy #${jobId})\n(Click icon to mark as applied)`
    });
  }
}

chrome.runtime.onMessage.addListener((msg, sender) => {
  const tabId = sender && sender.tab ? sender.tab.id : null;
  if (!msg || !msg.type) return;

  if (msg.type === "TAB_JOB_CHECK" && tabId) {
    updateTabIcon(tabId, msg.url || (sender.tab && sender.tab.url));
    return;
  }

  if (msg.type === "JOB_APPLIED" && msg.jobId) {
    (async () => {
      const history = await getHistory();
      const existing = history[msg.jobId] || {};
      const nowIso = new Date().toISOString();

      const updated = {
        jobId: msg.jobId,
        status: existing.status === "sent" ? "sent" : msg.eventType,
        clickedAt: existing.clickedAt || nowIso,
        sentAt: existing.sentAt || (msg.eventType === "sent" ? nowIso : null),
        title: msg.title || existing.title || ""
      };

      if (msg.eventType === "sent") {
        updated.status = "sent";
        updated.sentAt = nowIso;
      } else if (msg.eventType === "clicked_reply") {
        updated.clickedAt = nowIso;
      }

      history[msg.jobId] = updated;
      await chrome.storage.local.set({ [STORAGE_KEY]: history });

      if (tabId) {
        await updateTabIcon(tabId, msg.url || (sender.tab && sender.tab.url));
      }
    })();
  }
});

chrome.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
  if (changeInfo.url || changeInfo.status === "complete") {
    updateTabIcon(tabId, changeInfo.url || (tab && tab.url));
  }
});

chrome.tabs.onActivated.addListener(async (activeInfo) => {
  try {
    const tab = await chrome.tabs.get(activeInfo.tabId);
    updateTabIcon(activeInfo.tabId, tab && tab.url);
  } catch (_) {}
});

chrome.action.onClicked.addListener(async (tab) => {
  if (!tab || !tab.id || !tab.url) return;
  const jobId = extractJobId(tab.url);
  if (!jobId) return;

  const history = await getHistory();
  if (history[jobId]) {
    delete history[jobId];
  } else {
    history[jobId] = {
      jobId,
      status: "sent",
      clickedAt: new Date().toISOString(),
      sentAt: new Date().toISOString(),
      title: tab.title || ""
    };
  }
  await chrome.storage.local.set({ [STORAGE_KEY]: history });
  await updateTabIcon(tab.id, tab.url);
});
