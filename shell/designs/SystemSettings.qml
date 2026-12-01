pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../common"
import "../services"

Item {
    id: root
    implicitHeight: content.implicitHeight
    property var processes: []
    property string processFilter: ""
    property int pendingPid: 0

    function refreshProcesses(): void {
        const user = Quickshell.env("USER") || Quickshell.env("LOGNAME") || "";
        if (user.length === 0) {
            processes = [];
            return;
        }
        processQuery.exec(["ps", "-u", user, "-o", "pid=,%cpu=,%mem=,comm=", "--sort=-%cpu"]);
    }

    function readProcesses(output: string): void {
        const protectedNames = ["qs", "quickshell", "Hyprland", "hyprland", "systemd", "salchipapa-shell", "ps", "kill"];
        const rows = [];
        const lines = output.trim().split("\n");
        for (let i = 0; i < lines.length; ++i) {
            const fields = lines[i].trim().split(/\s+/);
            if (fields.length < 4)
                continue;
            const pid = Number(fields[0]);
            const name = fields.slice(3).join(" ");
            if (!Number.isFinite(pid) || pid <= 0 || protectedNames.includes(name))
                continue;
            rows.push({ pid: pid, name: name, cpu: fields[1], memory: fields[2] });
        }
        processes = rows;
    }

    function endProcess(pid: int): void {
        if (pid <= 0)
            return;
        processTerminator.exec(["kill", "-TERM", String(pid)]);
        pendingPid = 0;
        refreshTimer.restart();
    }

    onVisibleChanged: if (visible) refreshProcesses()

    Process {
        id: processQuery
        stdout: StdioCollector {
            id: processOutput
            onStreamFinished: root.readProcesses(processOutput.text)
        }
    }
    Process { id: processTerminator }
    Timer {
        id: refreshTimer
        interval: 500
        onTriggered: root.refreshProcesses()
    }
    Timer {
        interval: 3000
        repeat: true
        running: root.visible
        onTriggered: root.refreshProcesses()
    }

    Column {
        id: content
        width: parent.width
        spacing: Theme.space(4)

        // Idioma de la shell (common/I18n.qml): cambia en vivo
        SettingGroup {
            title: I18n.t("Language")
            width: parent.width
            Item {
                width: parent.width
                height: 48
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("Shell language")
                    color: Theme.text
                    font.family: Theme.bodyFontFamily
                    font.pixelSize: Theme.fontPx(13)
                }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Repeater {
                        // Cada idioma con su propio nombre (así lo encuentra quien no entiende el otro)
                        model: [
                            { value: "auto", label: I18n.t("Auto") + " (" + (I18n.systemLanguage === "es" ? I18n.t("Español") : I18n.t("English")) + ")" },
                            { value: "en", label: I18n.t("English") },
                            { value: "es", label: I18n.t("Español") }
                        ]
                        delegate: Rectangle {
                            id: chip
                            required property var modelData
                            readonly property bool on: (Config.opt.language || "auto") === modelData.value
                            width: chipText.implicitWidth + 24
                            height: 32
                            radius: 8
                            color: on ? Theme.selectedFill : (chipMouse.containsMouse ? Theme.panelCardHi : Theme.panelCard)
                            border.width: on ? 1 : 0
                            border.color: Theme.green
                            Text {
                                id: chipText
                                anchors.centerIn: parent
                                text: chip.modelData.label
                                color: chip.on ? Theme.green : Theme.text
                                font.family: Theme.bodyFontFamily
                                font.pixelSize: Theme.fontPx(13)
                            }
                            MouseArea {
                                id: chipMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Config.opt.language = chip.modelData.value
                            }
                            KeyButton {
                                radius: chip.radius
                                onActivated: Config.opt.language = chip.modelData.value
                            }
                        }
                    }
                }
            }
        }

        Text {
            width: parent.width
            text: I18n.t("Auto follows your system language. Settings is still being translated.")
            color: Theme.tertiaryText
            wrapMode: Text.Wrap
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx(12)
        }

        SettingGroup {
            title: I18n.t("Input")
            width: parent.width
            SettingToggleRow {
                label: I18n.t("Touchpad")
                checked: Config.touchpadEnabled
                onToggled: Touchpad.toggle()
            }
        }

        Text {
            width: parent.width
            text: I18n.t("The keyboard's touchpad key also toggles it.")
            color: Theme.tertiaryText
            wrapMode: Text.Wrap
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx(12)
        }

        SettingGroup {
            title: I18n.t("Blur")
            width: parent.width
            SettingToggleRow {
                label: I18n.t("Window blur")
                checked: Config.windowBlurEnabled
                onToggled: Config.opt.windowBlurEnabled = !Config.windowBlurEnabled
            }
            SettingSliderRow {
                label: I18n.t("Blur size")
                value: Config.windowBlurSize
                from: 1; to: 20; unit: ""
                enabled: Config.windowBlurEnabled
                onMoved: v => Config.opt.windowBlurSize = v
            }
            SettingSliderRow {
                label: I18n.t("Blur passes")
                value: Config.windowBlurPasses
                from: 1; to: 6; unit: ""
                enabled: Config.windowBlurEnabled
                onMoved: v => Config.opt.windowBlurPasses = v
            }
        }

        Text {
            width: parent.width
            text: I18n.t("Global Hyprland blur. Per-app exceptions need window rules.")
            color: Theme.tertiaryText
            wrapMode: Text.Wrap
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx(12)
        }

        SectionTitle {
            text: I18n.t("Task manager")
        }

        Rectangle {
            width: parent.width
            height: processGroup.implicitHeight
            radius: Theme.radiusMedium
            color: Theme.panelCard
            Column {
                id: processGroup
                width: parent.width
                spacing: 8
                Item {
                    width: parent.width
                    height: 44
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("Running apps")
                        color: Theme.text
                        font.family: Theme.bodyFontFamily
                        font.pixelSize: Theme.fontPx(14)
                        font.bold: true
                    }
                    Text {
                        anchors.right: parent.right; anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "refresh"
                        color: refreshMouse.containsMouse ? Theme.text : Theme.secondaryText
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: Theme.iconPx(18)
                        MouseArea {
                            id: refreshMouse
                            anchors.fill: parent; anchors.margins: -6
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: root.refreshProcesses()
                        }
                        KeyButton {
                            radius: 6
                            onActivated: root.refreshProcesses()
                        }
                    }
                }
                Rectangle {
                    anchors.left: parent.left; anchors.right: parent.right
                    anchors.leftMargin: 10; anchors.rightMargin: 10
                    height: 36; radius: 10; color: Theme.panelCardHi
                    TextInput {
                        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        text: root.processFilter
                        onTextChanged: root.processFilter = text
                        color: Theme.text
                        font.family: Theme.bodyFontFamily
                        font.pixelSize: Theme.fontPx(13)
                        clip: true
                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: I18n.t("Filter")
                            color: Theme.tertiaryText
                            font: parent.font
                            visible: parent.text.length === 0
                        }
                    }
                }
                Flickable {
                    width: parent.width
                    height: Math.min(260, Math.max(42, processList.implicitHeight))
                    contentHeight: processList.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    Column {
                        id: processList
                        width: parent.width
                        spacing: 4
                        Repeater {
                            model: root.processes.filter(p => root.processFilter.trim() === "" || p.name.toLowerCase().includes(root.processFilter.trim().toLowerCase()))
                            delegate: Rectangle {
                                id: processRow
                                required property var modelData
                                width: processList.width - 20
                                height: 44
                                x: 10
                                radius: 10
                                color: Theme.panelCardHi
                                Text {
                                    anchors.left: parent.left; anchors.leftMargin: 10
                                    anchors.right: endButton.left; anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: processRow.modelData.name + I18n.t("  ·  PID ") + processRow.modelData.pid + "  ·  " + processRow.modelData.cpu + I18n.t("% CPU  ·  ") + processRow.modelData.memory + I18n.t("% RAM")
                                    color: Theme.text
                                    font.family: Theme.bodyFontFamily
                                    font.pixelSize: Theme.fontPx(12)
                                    elide: Text.ElideRight
                                }
                                Rectangle {
                                    id: endButton
                                    anchors.right: parent.right; anchors.rightMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: endLabel.implicitWidth + 20; height: 30; radius: 15
                                    color: processRow.modelData.pid === root.pendingPid ? Theme.red : Theme.panelCard
                                    Text {
                                        id: endLabel
                                        anchors.centerIn: parent
                                        text: processRow.modelData.pid === root.pendingPid ? I18n.t("Confirm") : I18n.t("End")
                                        color: Theme.text
                                        font.family: Theme.bodyFontFamily
                                        font.pixelSize: Theme.fontPx(12)
                                    }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (processRow.modelData.pid === root.pendingPid)
                                                root.endProcess(processRow.modelData.pid);
                                            else
                                                root.pendingPid = processRow.modelData.pid;
                                        }
                                    }
                                    // Igual que el clic: el primer Enter pide confirmar, el segundo termina
                                    KeyButton {
                                        radius: endButton.radius
                                        onActivated: {
                                            if (processRow.modelData.pid === root.pendingPid)
                                                root.endProcess(processRow.modelData.pid);
                                            else
                                                root.pendingPid = processRow.modelData.pid;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: I18n.t("No matching processes")
                        color: Theme.tertiaryText
                        font.family: Theme.bodyFontFamily
                        font.pixelSize: Theme.fontPx(12)
                        visible: root.processes.filter(p => root.processFilter.trim() === "" || p.name.toLowerCase().includes(root.processFilter.trim().toLowerCase())).length === 0
                    }
                }
            }
        }

        Text {
            width: parent.width
            text: I18n.t("Only your processes. End sends SIGTERM; session processes are hidden.")
            color: Theme.tertiaryText
            wrapMode: Text.Wrap
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx(12)
        }

        SettingGroup {
            title: I18n.t("Island")
            width: parent.width
            SettingSliderRow {
                label: I18n.t("Workspaces")
                value: Config.workspaceCount
                from: 1; to: 10; unit: ""
                onMoved: v => Config.opt.workspaceCount = v
            }
        }

        Text {
            width: parent.width
            text: I18n.t("Number of workspace indicators in the island.")
            color: Theme.tertiaryText
            wrapMode: Text.Wrap
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx(12)
        }

        Rectangle {
            width: parent.width
            height: infoColumn.implicitHeight + 24
            radius: Theme.radiusMedium
            color: Theme.panelCard
            Column {
                id: infoColumn
                anchors.left: parent.left; anchors.right: parent.right
                anchors.top: parent.top; anchors.margins: 12
                spacing: 8
                Text {
                    text: I18n.t("System information")
                    color: Theme.text
                    font.family: Theme.bodyFontFamily
                    font.pixelSize: Theme.fontPx(14)
                    font.bold: true
                }
                InfoRow { label: I18n.t("Compositor"); value: Quickshell.env("XDG_CURRENT_DESKTOP") || I18n.t("Hyprland") }
                InfoRow { label: I18n.t("Session"); value: Quickshell.env("XDG_SESSION_TYPE") || I18n.t("Wayland") }
                InfoRow { label: I18n.t("Settings file"); value: I18n.t("~/.config/salchipapa-shell/config.json") }
            }
        }

    }

    component InfoRow: Row {
        id: row
        property string label: ""
        property string value: ""
        width: parent.width
        spacing: 8
        Text {
            width: row.width * 0.32
            text: row.label
            color: Theme.secondaryText
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx(12)
        }
        Text {
            width: row.width * 0.68 - row.spacing
            text: row.value
            color: Theme.text
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx(12)
            elide: Text.ElideMiddle
        }
    }
}
