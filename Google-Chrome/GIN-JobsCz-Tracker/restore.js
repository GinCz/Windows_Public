(() => {
  "use strict";

  const STORAGE_KEY = "gin_jobs_cz_history_v1";
  const pickBtn = document.getElementById("pick-btn");
  const fileInput = document.getElementById("file-input");
  const statusEl = document.getElementById("status");

  pickBtn.addEventListener("click", () => fileInput.click());

  fileInput.addEventListener("change", () => {
    const file = fileInput.files && fileInput.files[0];
    if (!file) return;

    const reader = new FileReader();
    reader.onload = () => {
      try {
        const parsed = JSON.parse(String(reader.result || "{}"));
        const imported = parsed && parsed.history && typeof parsed.history === "object"
          ? parsed.history
          : (parsed && typeof parsed === "object" ? parsed : null);

        if (!imported) throw new Error("Invalid backup format.");

        chrome.storage.local.get([STORAGE_KEY], (res) => {
          const current = res && res[STORAGE_KEY] ? res[STORAGE_KEY] : {};
          const merged = { ...current, ...imported };
          chrome.storage.local.set({ [STORAGE_KEY]: merged }, () => {
            const count = Object.keys(imported).length;
            const total = Object.keys(merged).length;
            statusEl.style.color = "#10b981";
            statusEl.textContent = `Restored ${count} records (total in storage: ${total}). You can close this tab.`;
          });
        });
      } catch (err) {
        statusEl.style.color = "#ef4444";
        statusEl.textContent = `Error: ${err.message}`;
      }
    };
    reader.readAsText(file);
  });
})();
