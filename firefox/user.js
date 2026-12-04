// --- Zen Internet transparency on Firefox (added 2026-11-24) ---
// Undo: delete these lines (or this file) AND reset each pref in about:config,
// because Firefox copies user.js values into prefs.js.
// Let pages render with a transparent background (Zen Internet's transparent styles).
user_pref("browser.tabs.allow_transparent_browser", true);
// Give the Firefox window an alpha channel on X11 so picom can show the desktop through it.
user_pref("mozilla.widget.use-argb-visuals", true);
// Load chrome/userChrome.css (makes the browser area behind pages transparent).
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// --- Dark mode for websites (added 2026-11-28) ---
// Tell every site "prefer dark" (0 = dark), whatever Firefox's own toolbar theme is.
// The system now says the same through the portal; this makes Firefox certain to pass it on.
user_pref("layout.css.prefers-color-scheme.content-override", 0);
