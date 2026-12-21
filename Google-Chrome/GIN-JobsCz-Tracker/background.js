"use strict";

importScripts("portals.js");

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

function findRecord(history, info) {
  if (!info) return null;
  const direct = history[info.key];
  if (direct && direct.status === "sent") return direct;
  if (info.legacyId && history[info.legacyId] && history[info.legacyId].status === "sent") {
    return history[info.legacyId];
  }
  return null;
}

async function updateTabIcon(tabId, urlStr) {
  if (!tabId || tabId < 0) return;
  const info = self.GIN_PORTALS.extractJobInfo(urlStr);

  if (!info) {
    await chrome.action.setIcon({ tabId, path: ICONS.grey });
    await chrome.action.setTitle({ tabId, title: "GIN Job Tracker v005 (not a vacancy page)" });
    return;
  }

  const history = await getHistory();
  const rec = findRecord(history, info);

  if (rec) {
    const dt = formatDateTime(rec.sentAt || rec.clickedAt);
    await chrome.action.setIcon({ tabId, path: ICONS.green });
    await chrome.action.setTitle({
      tabId,
      title: `Applied on ${info.portal}\nDate: ${dt}\nID: ${info.id}\n(Click icon to reset)`
    });
  } else {
    await chrome.action.setIcon({ tabId, path: ICONS.grey });
    await chrome.action.setTitle({
      tabId,
      title: `${info.portal}: Not applied yet (#${info.id})\n(Click icon to mark as applied)`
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

  if (msg.type === "JOB_APPLIED" && msg.jobKey && msg.eventType === "sent") {
    (async () => {
      const history = await getHistory();
      history[msg.jobKey] = {
        jobKey: msg.jobKey,
        portal: msg.portal || "",
        status: "sent",
        sentAt: new Date().toISOString(),
        title: msg.title || ""
      };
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
  const info = self.GIN_PORTALS.extractJobInfo(tab.url);
  if (!info) return;

  const history = await getHistory();
  const existing = findRecord(history, info);
  if (existing) {
    delete history[info.key];
    if (info.legacyId) delete history[info.legacyId];
  } else {
    history[info.key] = {
      jobKey: info.key,
      portal: info.portal,
      status: "sent",
      sentAt: new Date().toISOString(),
      title: tab.title || ""
    };
  }
  await chrome.storage.local.set({ [STORAGE_KEY]: history });
  await updateTabIcon(tab.id, tab.url);
});
