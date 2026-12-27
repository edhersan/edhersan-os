import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: "#111622"

    property int stage

    onStageChanged: {
        if (stage == 2) {
            introAnimation.running = true;
        } else if (stage == 5) {
            outroAnimation.running = true;
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Image {
            id: banner
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -Kirigami.Units.gridUnit
            width: Math.min(parent.width * 0.82, 1280)
            height: Math.min(parent.height * 0.72, 720)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true
            source: "file:///usr/share/edhersanos/boot-banner.png"
        }

        Rectangle {
            id: progressTrack
            width: Math.min(parent.width * 0.36, 460)
            height: 6
            radius: 3
            color: "#1c2538"
            border.color: "#a3c6e8"
            border.width: 1
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: banner.bottom
            anchors.topMargin: Kirigami.Units.gridUnit * 1.5
            clip: true

            Rectangle {
                id: progressFill
                height: parent.height - 2
                y: 1
                width: Math.max(24, parent.width * 0.28)
                radius: 2
                color: "#b52b50"

                SequentialAnimation on x {
                    loops: Animation.Infinite
                    running: Kirigami.Units.longDuration > 1 && root.stage < 5
                    NumberAnimation {
                        from: 1
                        to: progressTrack.width - progressFill.width - 1
                        duration: 1100
                        easing.type: Easing.InOutQuad
                    }
                    NumberAnimation {
                        from: progressTrack.width - progressFill.width - 1
                        to: 1
                        duration: 1100
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }
    }

    OpacityAnimator {
        id: introAnimation
        running: false
        target: content
        from: 0
        to: 1
        duration: Kirigami.Units.veryLongDuration * 2
        easing.type: Easing.InOutQuad
    }

    OpacityAnimator {
        id: outroAnimation
        running: false
        target: content
        from: 1
        to: 0
        duration: Kirigami.Units.longDuration
        easing.type: Easing.InOutQuad
    }
}
