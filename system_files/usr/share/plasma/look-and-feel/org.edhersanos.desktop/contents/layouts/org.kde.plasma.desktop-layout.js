// EdhersanOS Official KDE Plasma 6 Desktop Layout
// Top bar: fixed full-width panel (Kickoff + spacer + System Tray + Digital Clock)
// Bottom dock: floating centered auto-hide Icons-Only Task Manager

// Remove all existing panels to avoid duplicating the default Plasma panel
const existingPanels = panels();
for (let i = existingPanels.length - 1; i >= 0; --i) {
    existingPanels[i].remove();
}

// 1. Top Bar (full width, fixed)
const topPanel = new Panel("org.kde.panel");
topPanel.location = "top";
topPanel.height = 30;
topPanel.floating = false;
topPanel.hiding = "none";
topPanel.lengthMode = "fill";

const kickoff = topPanel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["General"];
kickoff.writeConfig("icon", "edhersanos");
kickoff.writeConfig("menuLabel", "");
kickoff.reloadConfig();

topPanel.addWidget("org.kde.plasma.panelspacer");

topPanel.addWidget("org.kde.plasma.systemtray");

const clock = topPanel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", "BesideTime");
clock.reloadConfig();

// 2. Bottom Dock (floating, centered, auto-hide)
const dock = new Panel("org.kde.panel");
dock.location = "bottom";
dock.height = 54;
dock.floating = true;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "autohide";

const iconTasks = dock.addWidget("org.kde.plasma.icontasks");
iconTasks.currentConfigGroup = ["General"];
iconTasks.writeConfig("groupingStrategy", 0);
iconTasks.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:io.github.kolunmi.Bazaar.desktop",
    "applications:brave-browser.desktop"
]);
iconTasks.reloadConfig();

// 3. Apply EdhersanOS wallpaper to all desktops/screens
const allDesktops = desktops();
for (let i = 0; i < allDesktops.length; ++i) {
    const d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/EdhersanOS/");
    d.reloadConfig();
}
