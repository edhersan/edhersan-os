// EdhersanOS Official KDE Plasma 6 Liquid Glass Desktop Layout
// Top Bar: floating translucent island with Andromeda Launcher, Global Menu,
//          compact clock, system tray, Plasma Control Centre, and Panel Colorizer.
// Bottom Dock: floating centered dodge-windows dock with native launchers & trash.
// Panel Colorizer uses sourceType: 1 (System Color) so both panels follow Dark & Light modes live.

function hasWidget(widgetId) {
    return typeof knownWidgetTypes !== "undefined" &&
        knownWidgetTypes.indexOf(widgetId) !== -1;
}

const presetBase = userDataPath() + "/.config/panel-colorizer/presets";

const topGlobalSettings = {
    panel: {
        normal: {
            enabled: true,
            blurBehind: true,
            backgroundColor: {
                enabled: true,
                lightnessValue: 0.5,
                saturationValue: 0.5,
                alpha: 0.68,
                systemColor: "backgroundColor",
                systemColorSet: "Window",
                custom: "#151824",
                followColor: 0,
                saturationEnabled: false,
                lightnessEnabled: false,
                sourceType: 1
            },
            border: {
                enabled: true,
                customSides: false,
                width: 1,
                color: {
                    enabled: true,
                    lightnessValue: 0.5,
                    saturationValue: 0.5,
                    alpha: 0.2,
                    systemColor: "textColor",
                    systemColorSet: "Window",
                    custom: "#bedafa",
                    followColor: 0,
                    saturationEnabled: false,
                    lightnessEnabled: false,
                    sourceType: 1
                }
            },
            radius: {
                enabled: true,
                corner: { topLeft: 14, topRight: 14, bottomRight: 14, bottomLeft: 14 }
            },
            shadow: {
                background: {
                    enabled: true,
                    size: 12,
                    xOffset: 0,
                    yOffset: 2,
                    color: { enabled: true, alpha: 0.28, custom: "#000000", sourceType: 0 }
                }
            },
            padding: { enabled: true, side: { left: 8, right: 8, top: 2, bottom: 2 } },
            margin: { enabled: true, side: { left: 8, right: 8, top: 4, bottom: 0 } }
        }
    },
    nativePanel: {
        background: { enabled: true, opacity: 0, shadow: false },
        floatingDialogs: true,
        floatingDialogsAllowOverride: true
    }
};

const dockGlobalSettings = {
    panel: {
        normal: {
            enabled: true,
            blurBehind: true,
            backgroundColor: {
                enabled: true,
                lightnessValue: 0.5,
                saturationValue: 0.5,
                alpha: 0.64,
                systemColor: "backgroundColor",
                systemColorSet: "Window",
                custom: "#151824",
                followColor: 0,
                saturationEnabled: false,
                lightnessEnabled: false,
                sourceType: 1
            },
            border: {
                enabled: true,
                customSides: false,
                width: 1,
                color: {
                    enabled: true,
                    lightnessValue: 0.5,
                    saturationValue: 0.5,
                    alpha: 0.22,
                    systemColor: "textColor",
                    systemColorSet: "Window",
                    custom: "#bedafa",
                    followColor: 0,
                    saturationEnabled: false,
                    lightnessEnabled: false,
                    sourceType: 1
                }
            },
            radius: {
                enabled: true,
                corner: { topLeft: 18, topRight: 18, bottomRight: 18, bottomLeft: 18 }
            },
            shadow: {
                background: {
                    enabled: true,
                    size: 16,
                    xOffset: 0,
                    yOffset: 3,
                    color: { enabled: true, alpha: 0.3, custom: "#000000", sourceType: 0 }
                }
            },
            padding: { enabled: true, side: { left: 10, right: 10, top: 4, bottom: 4 } },
            margin: { enabled: true, side: { left: 0, right: 0, top: 0, bottom: 6 } }
        }
    },
    nativePanel: {
        background: { enabled: true, opacity: 0, shadow: false },
        floatingDialogs: true,
        floatingDialogsAllowOverride: true
    }
};

// Remove all existing panels to avoid duplicating the default Plasma panel
const existingPanels = panels();
for (let i = existingPanels.length - 1; i >= 0; --i) {
    existingPanels[i].remove();
}

const launcherId = hasWidget("AndromedaLauncher")
    ? "AndromedaLauncher"
    : "org.kde.plasma.kickoff";

const controlCenterId = hasWidget("org.cesar.plasmacontrolcenter")
    ? "org.cesar.plasmacontrolcenter"
    : (hasWidget("KdeControlStation")
        ? "KdeControlStation"
        : "org.edhersanos.controlcenter");

// 1. Top Bar (Liquid Glass, floating, compact)
const topPanel = new Panel("org.kde.panel");
topPanel.location = "top";
topPanel.height = 30;
topPanel.floating = true;
topPanel.hiding = "none";
topPanel.lengthMode = "fill";

const topLauncher = topPanel.addWidget(launcherId);
topLauncher.currentConfigGroup = ["General"];
topLauncher.writeConfig("icon", "edhersanos");
topLauncher.writeConfig("menuLabel", "");
topLauncher.writeConfig("useCustomButtonImage", true);
topLauncher.writeConfig("customButtonImage", "edhersanos");
topLauncher.reloadConfig();

if (hasWidget("org.kde.plasma.appmenu")) {
    topPanel.addWidget("org.kde.plasma.appmenu");
}

topPanel.addWidget("org.kde.plasma.panelspacer");

const clock = topPanel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", "BesideTime");
clock.reloadConfig();

topPanel.addWidget("org.kde.plasma.systemtray");

const controlCenter = topPanel.addWidget(controlCenterId);
if (controlCenterId === "KdeControlStation") {
    controlCenter.currentConfigGroup = ["General"];
    controlCenter.writeConfig("showInstallers", false);
    controlCenter.writeConfig("showMediaControls", true);
    controlCenter.writeConfig("showPowerOptions", true);
    controlCenter.reloadConfig();
} else if (controlCenterId === "org.edhersanos.controlcenter") {
    controlCenter.currentConfigGroup = ["General"];
    controlCenter.writeConfig("showMediaControls", true);
    controlCenter.writeConfig("showPowerShortcuts", true);
    controlCenter.reloadConfig();
}

if (hasWidget("luisbocanegra.panel.colorizer")) {
    const topColorizer = topPanel.addWidget("luisbocanegra.panel.colorizer");
    topColorizer.currentConfigGroup = ["General"];
    topColorizer.writeConfig("isEnabled", true);
    topColorizer.writeConfig("hideWidget", true);
    topColorizer.writeConfig("lastPreset", presetBase + "/edhersanos-liquid-glass-top");
    topColorizer.writeConfig("globalSettings", JSON.stringify(topGlobalSettings));
    topColorizer.reloadConfig();
}

// 2. Bottom Dock (floating, centered, dodge windows)
const dock = new Panel("org.kde.panel");
dock.location = "bottom";
dock.height = 56;
dock.floating = true;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "dodgewindows";

const dockLauncher = dock.addWidget(launcherId);
dockLauncher.currentConfigGroup = ["General"];
dockLauncher.writeConfig("icon", "edhersanos");
dockLauncher.writeConfig("menuLabel", "");
dockLauncher.writeConfig("useCustomButtonImage", true);
dockLauncher.writeConfig("customButtonImage", "edhersanos");
dockLauncher.reloadConfig();

const iconTasks = dock.addWidget("org.kde.plasma.icontasks");
iconTasks.currentConfigGroup = ["General"];
iconTasks.writeConfig("groupingStrategy", 0);
iconTasks.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:brave-browser.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:com.visualstudio.code.desktop",
    "applications:com.discordapp.Discord.desktop",
    "applications:com.valvesoftware.Steam.desktop",
    "applications:edhersanos-apps-utiles.desktop",
    "applications:systemsettings.desktop"
]);
iconTasks.reloadConfig();

if (hasWidget("org.kde.plasma.trash")) {
    dock.addWidget("org.kde.plasma.trash");
}

if (hasWidget("luisbocanegra.panel.colorizer")) {
    const dockColorizer = dock.addWidget("luisbocanegra.panel.colorizer");
    dockColorizer.currentConfigGroup = ["General"];
    dockColorizer.writeConfig("isEnabled", true);
    dockColorizer.writeConfig("hideWidget", true);
    dockColorizer.writeConfig("lastPreset", presetBase + "/edhersanos-liquid-glass-dock");
    dockColorizer.writeConfig("globalSettings", JSON.stringify(dockGlobalSettings));
    dockColorizer.reloadConfig();
}

// 3. Apply EdhersanOS wallpaper to all desktops/screens
const allDesktops = desktops();
for (let i = 0; i < allDesktops.length; ++i) {
    const d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/EdhersanOS/");
    d.reloadConfig();
}
