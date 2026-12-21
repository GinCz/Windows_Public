"use strict";

importScripts("portals.js");

const STORAGE_KEY = "gin_jobs_cz_history_v1";
const REMOTE_MANIFEST_URL = "https://raw.githubusercontent.com/GinCz/Windows_Public/main/Google-Chrome/GIN-JobsCz-Tracker/manifest.json";
const UPDATE_PROTOCOL_URL = "gin-jobtracker-update://run";
const MENU_UPDATE_ID = "gin-check-github-update";
const MENU_BACKUP_ID = "gin-backup-history";
const MENU_RESTORE_ID = "gin-restore-history";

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

function compareSemver(a, b) {
  const pa = String(a || "0").split(".").map((n) => parseInt(n, 10) || 0);
  const pb = String(b || "0").split(".").map((n) => parseInt(n, 10) || 0);
  for (let i = 0; i < Math.max(pa.length, pb.length); i++) {
    const diff = (pa[i] || 0) - (pb[i] || 0);
    if (diff !== 0) return diff;
  }
  return 0;
}

function ensureContextMenu() {
  chrome.contextMenus.removeAll(() => {
    chrome.contextMenus.create({
      id: MENU_BACKUP_ID,
      title: "Backup History (Export JSON)",
      contexts: ["action"]
    });
    chrome.contextMenus.create({
      id: MENU_RESTORE_ID,
      title: "Restore History (Import JSON)",
      contexts: ["action"]
    });
    chrome.contextMenus.create({
      id: MENU_UPDATE_ID,
      title: "Update from GitHub",
      contexts: ["action"]
    });
  });
}

chrome.runtime.onInstalled.addListener(ensureContextMenu);
chrome.runtime.onStartup.addListener(ensureContextMenu);

async function checkForUpdates(tabId) {
  try {
    await chrome.action.setBadgeBackgroundColor({ color: "#3b82f6" });
    await chrome.action.setBadgeText({ text: "..." });

    const resp = await fetch(`${REMOTE_MANIFEST_URL}?t=${Date.now()}`, { cache: "no-store" });
    if (!resp.ok) throw new Error(`HTTP ${resp.status}`);
    const remote = await resp.json();
    const local = chrome.runtime.getManifest();

    if (compareSemver(remote.version, local.version) > 0) {
      const verTag = remote.version_name || `v${remote.version}`;
      await chrome.action.setBadgeBackgroundColor({ color: "#10b981" });
      await chrome.action.setBadgeText({ text: "UPD" });
      if (tabId && tabId > 0) {
        await chrome.action.setTitle({
          tabId,
          title: `Updating to ${verTag} (current: ${local.version_name || local.version})...`
        });
      }
      await chrome.tabs.create({ url: UPDATE_PROTOCOL_URL });
    } else {
      await chrome.action.setBadgeBackgroundColor({ color: "#10b981" });
      await chrome.action.setBadgeText({ text: "OK" });
      if (tabId && tabId > 0) {
        await chrome.action.setTitle({
          tabId,
          title: `Up to date (${local.version_name || local.version}) — checked ${formatDateTime(new Date().toISOString())}`
        });
      }
      setTimeout(() => {
        chrome.action.setBadgeText({ text: "" }).catch(() => {});
      }, 4000);
    }
  } catch (err) {
    await chrome.action.setBadgeBackgroundColor({ color: "#ef4444" });
    await chrome.action.setBadgeText({ text: "ERR" });
    setTimeout(() => {
      chrome.action.setBadgeText({ text: "" }).catch(() => {});
    }, 4000);
  }
}

async function backupHistory() {
  try {
    const history = await getHistory();
    const local = chrome.runtime.getManifest();
    const payload = JSON.stringify({
      app: "GIN Job Tracker",
      version: local.version_name || local.version,
      exportedAt: new Date().toISOString(),
      count: Object.keys(history).length,
      history
    }, null, 2);

    const b64 = btoa(unescape(encodeURIComponent(payload)));
    const dateTag = new Date().toISOString().slice(0, 10);
    await chrome.downloads.download({
      url: `data:application/json;base64,${b64}`,
      filename: `GIN-JobTracker-Backup_${dateTag}.json`,
      saveAs: true
    });
  } catch (_) {}
}

chrome.contextMenus.onClicked.addListener((info, tab) => {
  if (info.menuItemId === MENU_UPDATE_ID) {
    checkForUpdates(tab && tab.id);
  } else if (info.menuItemId === MENU_BACKUP_ID) {
    backupHistory();
  } else if (info.menuItemId === MENU_RESTORE_ID) {
    chrome.tabs.create({ url: chrome.runtime.getURL("restore.html") });
  }
});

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
    await chrome.action.setTitle({ tabId, title: "GIN Job Tracker v010 (not a vacancy page)" });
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
