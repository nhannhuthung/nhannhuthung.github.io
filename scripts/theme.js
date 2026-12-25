/* ---------------------------------------------------------------
   Theme: "light" = archival paper, "dark" = midnight gallery.

   Load this in <head> WITHOUT defer on every page, so the
   data-theme attribute is set before the first paint and the page
   never flashes the wrong palette. The palettes themselves live in
   styles/theme.css.
   --------------------------------------------------------------- */
function applyTheme(theme) {
    document.documentElement.setAttribute("data-theme", theme);
    const btn = document.getElementById("theme-toggle");
    if (btn) btn.textContent = theme === "dark" ? "☀" : "☾";
    // the switch's caption names the theme it changes to
    if (document.readyState !== "loading") updateHeaderTips();
}

/* ---------------------------------------------------------------
   Hover captions for the header controls on every page: the language
   toggle, the light/dark switch and the search icon. styles/theme.css
   shows each one from the control's data-tip. Each page's
   toggleLanguage() calls updateHeaderTips() after switching language.

   The language caption is written in the language it switches TO, so
   someone who landed on the wrong language can still read it.
   --------------------------------------------------------------- */
const HEADER_TIPS = {
    en: {
        language: "Chuyển sang tiếng Việt",
        dark: "Switch to dark mode",
        light: "Switch to light mode",
        search: "Search",
    },
    vi: {
        language: "Switch to English",
        dark: "Chuyển sang giao diện tối",
        light: "Chuyển sang giao diện sáng",
        search: "Tìm kiếm",
    },
};

function updateHeaderTips() {
    const tips = HEADER_TIPS[localStorage.getItem("language") === "vi" ? "vi" : "en"];
    const dark = document.documentElement.getAttribute("data-theme") === "dark";

    const langToggle = document.getElementById("lang-toggle");
    if (langToggle) langToggle.setAttribute("data-tip", tips.language);

    // these two are icons, so screen readers read the caption as their name
    const themeToggle = document.getElementById("theme-toggle");
    if (themeToggle) {
        const text = dark ? tips.light : tips.dark;
        themeToggle.setAttribute("data-tip", text);
        themeToggle.setAttribute("aria-label", text);
    }
    document.querySelectorAll(".search-button").forEach(button => {
        button.setAttribute("data-tip", tips.search);
        button.setAttribute("aria-label", tips.search);
    });
}

function toggleTheme() {
    const next =
        document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
    localStorage.setItem("theme", next);
    applyTheme(next);
}

// run now (before paint) for the attribute, and again on load for the button
applyTheme(localStorage.getItem("theme") || "light");
document.addEventListener("DOMContentLoaded", function () {
    applyTheme(localStorage.getItem("theme") || "light");
});
