import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray

PanelWindow {
    id: bar
    required property var state
    required property var modelData
    screen: modelData
    color: "transparent"
    anchors { left: true; right: true; bottom: true }
    margins.left: Math.round(screen.width * Theme.barSideRatio)
    margins.right: Math.round(screen.width * Theme.barSideRatio)
    implicitHeight: Theme.barHeight
    exclusiveZone: implicitHeight
    property bool compact: width < 1000
    SystemClock { id: clock; precision: SystemClock.Seconds }
    ShellFrame {
        anchors.fill: parent
        RowLayout {
            anchors.fill: parent
            spacing: 0
            Row {
                Layout.alignment: Qt.AlignVCenter
                Repeater {
                    model: bar.state.workspaces.filter(w => bar.state.preview || w.output === bar.screen.name).sort((a, b) => a.idx - b.idx)
                    delegate: Rectangle {
                        required property var modelData
                        width: Theme.barHeight - 4
                        height: Theme.barHeight - 4
                        color: modelData.is_urgent ? Theme.colors.error : (modelData.is_active ? Theme.colors.border : (workspaceMouse.containsMouse ? Theme.colors.surfaceAlt : Theme.colors.background))
                        Text { anchors.centerIn: parent; text: parent.modelData.idx; font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text }
                        MouseArea {
                            id: workspaceMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: bar.state.focusWorkspace(bar.screen.name, parent.modelData.idx)
                            onWheel: event => { if (!bar.state.preview) Quickshell.execDetached(["niri", "msg", "action", event.angleDelta.y > 0 ? "focus-workspace-up" : "focus-workspace-down"]); }
                        }
                    }
                }
            }
            Item { Layout.fillWidth: true }
            Row {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter
                Repeater {
                    model: SystemTray.items
                    delegate: Image {
                        required property var modelData
                        width: 16; height: 16
                        source: modelData.icon
                        sourceSize.width: 16; sourceSize.height: 16
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            onClicked: event => {
                                if (event.button === Qt.RightButton || parent.modelData.onlyMenu) parent.modelData.display(bar, mapToItem(bar.contentItem, 0, 0).x, 0);
                                else if (event.button === Qt.MiddleButton) parent.modelData.secondaryActivate();
                                else parent.modelData.activate();
                            }
                            onWheel: event => parent.modelData.scroll(event.angleDelta.y, false)
                        }
                    }
                }
            }
            Text {
                visible: !bar.compact && bar.state.telemetry.temperature !== null && bar.state.telemetry.temperature !== undefined
                text: "[c:" + bar.state.telemetry.temperature + "°]"
                font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text
                leftPadding: 2; rightPadding: 2
            }
            Text {
                visible: !bar.compact && !!bar.state.telemetry.memory
                text: bar.state.telemetry.memory ? "[m:" + bar.state.telemetry.memory.used.toFixed(1) + "Gi/" + Math.round(bar.state.telemetry.memory.total) + "Gi]" : ""
                font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text
                leftPadding: 2; rightPadding: 2
            }
            Text {
                visible: bar.state.telemetry.brightness !== null && bar.state.telemetry.brightness !== undefined
                text: "[br:" + bar.state.telemetry.brightness + "%]"
                font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text
                leftPadding: 2; rightPadding: 2
                MouseArea { anchors.fill: parent; onClicked: bar.state.togglePopup("controls"); onWheel: event => bar.state.setBrightness(event.angleDelta.y > 0 ? "up" : "down") }
            }
            Text {
                text: !bar.state.haveAudio ? "[v:—]" : bar.state.muted ? "[v:mut]" : "[v:" + bar.state.volume + "%]"
                font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text
                leftPadding: 2; rightPadding: 2
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => event.button === Qt.RightButton ? bar.state.togglePopup("controls") : bar.state.setVolume("mute")
                    onWheel: event => bar.state.setVolume(event.angleDelta.y > 0 ? "up" : "down")
                }
            }
            Text {
                visible: !!bar.state.telemetry.battery
                text: {
                    const battery = bar.state.telemetry.battery;
                    if (!battery) return "";
                    const suffix = battery.status === "Charging" ? "chg" : battery.status === "Discharging" ? "dis" : "ac";
                    return "[b:" + battery.percentage + "%" + suffix + "]";
                }
                font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text
                leftPadding: 2; rightPadding: 2
                MouseArea { anchors.fill: parent; onClicked: bar.state.togglePopup("controls") }
            }
            Text {
                text: {
                    const network = bar.state.telemetry.network;
                    return !network || network.kind === "disconnected" ? "[w:dis]" : network.kind === "ethernet" ? "[w:eth]" : "[w:" + network.dbm + "dBm]";
                }
                font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text
                leftPadding: 2; rightPadding: 2
                MouseArea { anchors.fill: parent; onClicked: { bar.state.togglePopup("controls"); bar.state.refreshConnections(); } }
            }
            Text {
                text: "[" + Qt.formatDateTime(clock.date, "yyyy-MM-dd") + " W" + bar.state.isoWeek(clock.date) + "-" + (clock.date.getDay() || 7) + " " + Qt.formatDateTime(clock.date, "HH:mm:ss") + "]"
                font.family: Theme.fonts.serif; font.pointSize: Theme.fonts.sizes.serifUi; color: Theme.colors.text
                leftPadding: 2; rightPadding: 2
                MouseArea { anchors.fill: parent; onClicked: bar.state.togglePopup("notifications") }
            }
        }
    }
}
