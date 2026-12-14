// Search box for the entry list. It filters what's already on the page, so
// nothing is sent anywhere: the text you type never leaves your browser.
(function () {
  const box = document.getElementById("entry-search");
  if (!box) return;
  const count = document.getElementById("search-count");
  const entries = Array.from(document.querySelectorAll("article.entry"));

  function plural(n) { return n + (n === 1 ? " entry" : " entries"); }

  function filter() {
    const words = box.value.toLowerCase().split(/\s+/).filter(Boolean);
    let shown = 0;
    entries.forEach((el) => {
      // Match on the entry's date and body only, not buttons like "Delete".
      const parts = [el.querySelector("time"), el.querySelector(".body")];
      const text = parts.map((n) => (n ? n.textContent : "")).join(" ").toLowerCase();
      const match = words.every((w) => text.includes(w));
      el.hidden = !match;
      if (match) shown++;
    });
    count.textContent = words.length
      ? plural(shown) + " match" + (shown === 1 ? "es" : "") + " (of " + entries.length + ")"
      : plural(entries.length);
  }

  box.addEventListener("input", filter);
})();
