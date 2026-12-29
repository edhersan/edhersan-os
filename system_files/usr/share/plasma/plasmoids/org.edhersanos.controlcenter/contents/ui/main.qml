import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    property bool wifiOn: false
    property bool btOn: false
    property bool nightLightOn: false
    property bool dndOn: false
    property bool isDarkTheme: true
    property int volumeLevel: 50
    property int brightnessLevel: 70
    property string mediaTitle: "Sin reproducción"
    property string mediaStatus: "Stopped"

    Plasmoid.icon: "preferences-system"
    Plasmoid.title: "Control Centre"

    Plasma5Support.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            const out = (data["stdout"] || "").trim();
            if (sourceName.indexOf("wifi_state") !== -1) {
                root.wifiOn = (out === "enabled");
            } else if (sourceName.indexOf("bt_state") !== -1) {
                root.btOn = (out.indexOf("yes") !== -1 || out.indexOf("unblocked") !== -1);
            } else if (sourceName.indexOf("nl_state") !== -1) {
                root.nightLightOn = (out === "true");
            } else if (sourceName.indexOf("dnd_state") !== -1) {
                root.dndOn = (out === "true");
            } else if (sourceName.indexOf("theme_state") !== -1) {
                root.isDarkTheme = (out !== "EdhersanOSLight");
            } else if (sourceName.indexOf("vol_state") !== -1) {
                const v = parseFloat(out);
                if (!isNaN(v)) {
                    root.volumeLevel = Math.max(0, Math.min(100, Math.round(v * 100)));
                }
            } else if (sourceName.indexOf("bri_state") !== -1) {
                const b = parseInt(out, 10);
                if (!isNaN(b)) {
                    root.brightnessLevel = Math.max(5, Math.min(100, b));
                }
            } else if (sourceName.indexOf("media_state") !== -1) {
                const parts = out.split("||");
                if (parts.length >= 2) {
                    root.mediaStatus = parts[0].trim();
                    root.mediaTitle = parts[1].trim() || "Sin reproducción";
                } else {
                    root.mediaStatus = "Stopped";
                    root.mediaTitle = "Sin reproducción";
                }
            }
            disconnectSource(sourceName);
        }
    }

    function runCmd(cmd) {
        execSource.connectSource(cmd);
    }

    function refreshAll() {
        runCmd("echo -n ''; #wifi_state\nnmcli radio wifi 2>/dev/null || echo disabled");
        runCmd("echo -n ''; #bt_state\nbluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo yes || echo no");
        runCmd("echo -n ''; #nl_state\nqdbus6 org.kde.KWin /org/kde/KWin/NightLight org.freedesktop.DBus.Properties.Get org.kde.KWin.NightLight inhibited 2>/dev/null | grep -q false && echo true || echo false");
        runCmd("echo -n ''; #dnd_state\nqdbus6 org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.DBus.Properties.Get org.freedesktop.Notifications Inhibited 2>/dev/null || echo false");
        runCmd("echo -n ''; #theme_state\nkreadconfig6 --file kdeglobals --group General --key ColorScheme --default EdhersanOS");
        runCmd("echo -n ''; #vol_state\nwpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{print $2}'");
        runCmd("echo -n ''; #bri_state\nbrightnessctl -m 2>/dev/null | awk -F, '{gsub(/%/,\"\",$4); print $4}'");
        runCmd("echo -n ''; #media_state\nprintf '%s||%s' \"$(playerctl status 2>/dev/null || echo Stopped)\" \"$(playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null || echo 'Sin reproducción')\"");
    }

    Timer {
        interval: 4000
        running: root.expanded
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshAll()
    }

    compactRepresentation: MouseArea {
        implicitWidth: Kirigami.Units.iconSizes.smallMedium + 8
        implicitHeight: Kirigami.Units.iconSizes.smallMedium + 8
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Kirigami.Units.iconSizes.smallMedium
            height: width
            source: "configure"
            color: parent.containsMouse ? "#a3c6e8" : "#f2f4f8"
        }
    }

    fullRepresentation: Rectangle {
        Layout.preferredWidth: 340
        Layout.preferredHeight: 476
        radius: 14
        color: Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b, 0.84)
        border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.22)
        border.width: 1

        component GlassToggle: Rectangle {
            property string label: ""
            property string iconName: ""
            property bool active: false
            signal clicked()

            Layout.fillWidth: true
            Layout.preferredHeight: 54
            radius: 11
            color: active
                ? "#47b52b50"
                : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
            border.color: active
                ? "#88e26686"
                : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.16)
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: active
                        ? "#b52b50"
                        : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14)

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 18
                        height: 18
                        source: iconName
                        color: active ? "#ffffff" : Kirigami.Theme.textColor
                    }
                }

                ColumnLayout {
                    spacing: 0
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: label
                        color: Kirigami.Theme.textColor
                        font.bold: true
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    QQC2.Label {
                        text: active ? "Activo" : "Apagado"
                        color: active ? "#b52b50" : Kirigami.Theme.disabledTextColor
                        font.pixelSize: 10
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: parent.clicked()
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            // 2x2 Quick Toggles
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                GlassToggle {
                    label: "Wi-Fi"
                    iconName: wifiOn ? "network-wireless-signal-excellent" : "network-wireless-disconnected"
                    active: root.wifiOn
                    onClicked: {
                        const target = root.wifiOn ? "off" : "on";
                        root.wifiOn = !root.wifiOn;
                        root.runCmd("nmcli radio wifi " + target);
                    }
                }

                GlassToggle {
                    label: "Bluetooth"
                    iconName: btOn ? "network-bluetooth-activated" : "network-bluetooth-inactive"
                    active: root.btOn
                    onClicked: {
                        const target = root.btOn ? "off" : "on";
                        root.btOn = !root.btOn;
                        root.runCmd("bluetoothctl power " + target);
                    }
                }

                GlassToggle {
                    label: "Luz nocturna"
                    iconName: "redshift-status-on"
                    active: root.nightLightOn
                    onClicked: {
                        root.nightLightOn = !root.nightLightOn;
                        root.runCmd("qdbus6 org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight.inhibit 2>/dev/null || true");
                    }
                }

                GlassToggle {
                    label: "No molestar"
                    iconName: "notifications-disabled"
                    active: root.dndOn
                    onClicked: {
                        root.dndOn = !root.dndOn;
                        root.runCmd("qdbus6 org.kde.plasmashell /org/freedesktop/Notifications org.freedesktop.Notifications.Inhibit 'ControlCentre' 'DND' '{}' >/dev/null 2>&1 || true");
                    }
                }
            }

            // Liquid Glass Dark / Light Theme toggle
            GlassToggle {
                Layout.preferredHeight: 44
                label: root.isDarkTheme ? "Modo oscuro (Liquid Glass)" : "Modo claro (Liquid Glass)"
                iconName: root.isDarkTheme ? "weather-clear-night" : "weather-clear"
                active: root.isDarkTheme
                onClicked: {
                    root.isDarkTheme = !root.isDarkTheme;
                    root.runCmd("/usr/bin/edhersan theme toggle");
                }
            }

            // Volume & Brightness sliders
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 92
                radius: 12
                color: "#1b223499"
                border.color: "#2ea3c6e8"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Kirigami.Icon { source: "audio-volume-high"; width: 18; height: 18 }
                        QQC2.Label { text: "Volumen"; color: "#dce6f5"; font.pixelSize: 11; Layout.preferredWidth: 54 }
                        QQC2.Slider {
                            Layout.fillWidth: true
                            from: 0; to: 100; stepSize: 2
                            value: root.volumeLevel
                            onMoved: {
                                root.volumeLevel = Math.round(value);
                                root.runCmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + (root.volumeLevel / 100).toFixed(2));
                            }
                        }
                        QQC2.Label { text: root.volumeLevel + "%"; color: "#a3c6e8"; font.pixelSize: 11; Layout.preferredWidth: 34 }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Kirigami.Icon { source: "brightness-high"; width: 18; height: 18 }
                        QQC2.Label { text: "Brillo"; color: "#dce6f5"; font.pixelSize: 11; Layout.preferredWidth: 54 }
                        QQC2.Slider {
                            Layout.fillWidth: true
                            from: 5; to: 100; stepSize: 5
                            value: root.brightnessLevel
                            onMoved: {
                                root.brightnessLevel = Math.round(value);
                                root.runCmd("brightnessctl set " + root.brightnessLevel + "% >/dev/null 2>&1 || true");
                            }
                        }
                        QQC2.Label { text: root.brightnessLevel + "%"; color: "#a3c6e8"; font.pixelSize: 11; Layout.preferredWidth: 34 }
                    }
                }
            }

            // Media controls
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 68
                radius: 12
                color: "#1b223499"
                border.color: "#2ea3c6e8"
                border.width: 1
                visible: Plasmoid.configuration.showMediaControls

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Kirigami.Icon {
                        source: "media-playback-start"
                        width: 24
                        height: 24
                    }
                    QQC2.Label {
                        text: root.mediaTitle
                        color: "#f2f4f8"
                        font.pixelSize: 12
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    QQC2.ToolButton {
                        icon.name: "media-skip-backward"
                        onClicked: root.runCmd("playerctl previous")
                    }
                    QQC2.ToolButton {
                        icon.name: root.mediaStatus === "Playing" ? "media-playback-pause" : "media-playback-start"
                        onClicked: root.runCmd("playerctl play-pause")
                    }
                    QQC2.ToolButton {
                        icon.name: "media-skip-forward"
                        onClicked: root.runCmd("playerctl next")
                    }
                }
            }

            // Single highlighted button: EdhersanOS Preferences
            QQC2.Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                text: "EdhersanOS Preferences"
                icon.name: "preferences-system"
                onClicked: {
                    root.expanded = false;
                    root.runCmd("systemsettings &");
                }
                background: Rectangle {
                    radius: 10
                    color: parent.hovered ? "#cc355e" : "#b52b50"
                    border.color: "#88ffa8be"
                    border.width: 1
                }
                contentItem: RowLayout {
                    spacing: 8
                    Item { Layout.fillWidth: true }
                    Kirigami.Icon { source: "edhersanos"; fallback: "preferences-system"; width: 18; height: 18 }
                    QQC2.Label { text: parent.parent.text; color: "#ffffff"; font.bold: true; font.pixelSize: 12 }
                    Item { Layout.fillWidth: true }
                }
            }

            // Power & Lock shortcuts
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                visible: Plasmoid.configuration.showPowerShortcuts

                QQC2.ToolButton {
                    Layout.fillWidth: true
                    icon.name: "system-lock-screen"
                    text: "Bloquear"
                    display: QQC2.AbstractButton.TextBesideIcon
                    onClicked: {
                        root.expanded = false;
                        root.runCmd("loginctl lock-session");
                    }
                }
                QQC2.ToolButton {
                    Layout.fillWidth: true
                    icon.name: "system-suspend"
                    text: "Suspender"
                    display: QQC2.AbstractButton.TextBesideIcon
                    onClicked: {
                        root.expanded = false;
                        root.runCmd("systemctl suspend");
                    }
                }
                QQC2.ToolButton {
                    Layout.fillWidth: true
                    icon.name: "system-reboot"
                    text: "Reiniciar"
                    display: QQC2.AbstractButton.TextBesideIcon
                    onClicked: {
                        root.expanded = false;
                        root.runCmd("systemctl reboot");
                    }
                }
                QQC2.ToolButton {
                    Layout.fillWidth: true
                    icon.name: "system-shutdown"
                    text: "Apagar"
                    display: QQC2.AbstractButton.TextBesideIcon
                    onClicked: {
                        root.expanded = false;
                        root.runCmd("systemctl poweroff");
                    }
                }
            }
        }
    }
}
