(() => {
    const root = document.documentElement;
    const preference = window.matchMedia("(prefers-color-scheme: dark)");
    let savedTheme = null;
    try {
        savedTheme = localStorage.getItem("gt-theme");
    } catch {
        // The theme also works when browser storage is unavailable.
    }
    if (savedTheme !== "light" && savedTheme !== "dark") savedTheme = null;

    function apply(theme) {
        root.dataset.theme = theme;
        const button = document.querySelector(".theme-toggle");
        if (button) {
            const dark = theme === "dark";
            button.hidden = false;
            button.textContent = dark ? "Light" : "Dark";
            button.setAttribute("aria-label", `Switch to ${dark ? "light" : "dark"} theme`);
            button.setAttribute("aria-pressed", String(dark));
        }
    }

    apply(savedTheme || (preference.matches ? "dark" : "light"));
    document.addEventListener("DOMContentLoaded", () => {
        apply(root.dataset.theme);
        document.querySelector(".theme-toggle").addEventListener("click", () => {
            savedTheme = root.dataset.theme === "dark" ? "light" : "dark";
            apply(savedTheme);
            try {
                localStorage.setItem("gt-theme", savedTheme);
            } catch {
                // Keep the current page usable without persistent storage.
            }
        });
    });
    preference.addEventListener("change", () => {
        if (!savedTheme) apply(preference.matches ? "dark" : "light");
    });
})();
