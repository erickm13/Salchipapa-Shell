pragma ComponentBehavior: Bound
// Centro de control, para mostrarse DENTRO de la Dynamic Island (modo "control").
// Interruptores rápidos (WiFi/Focus/Bluetooth/Game mode + lock/night light),
// cards de Sound y Display (clic -> su subpágina; Wi-Fi y Bluetooth también tienen la suya), y la lista de notificaciones.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"
import "../services"

Item {
    id: root
    // Más grande que el resto de la shell (Theme.fontPx con su escala): se lee mejor
    readonly property real uiScale: 1.25

    readonly property var defaultControlLayout: [
        { id: "wifi", size: 1 }, { id: "focus", size: 1 },
        { id: "bluetooth", size: 1 }, { id: "gameMode", size: 1 },
        { id: "sound", size: 2 }, { id: "display", size: 2 },
        { id: "record", size: 1 }, { id: "notifications", size: 2 }
    ]
    // Todo lo que está en la distribución se muestra (para ocultar algo, se quita en Ajustes)
    readonly property var activeControls: {
        try {
            const saved = JSON.parse(Config.controlCenterLayout || "");
            return Array.isArray(saved) && saved.length > 0 ? saved : defaultControlLayout;
        } catch (e) {
            return defaultControlLayout;
        }
    }
    readonly property var toggleIds: ["wifi", "focus", "bluetooth", "gameMode", "keys"]
    readonly property var cardIds: ["sound", "display", "record"]
    readonly property var activeToggles: activeControls.filter(item => toggleIds.includes(item.id))
    function hasControl(id: string): bool { return activeControls.some(item => item.id === id); }
    function controlSize(id: string): int {
        const item = activeControls.find(entry => entry.id === id);
        return item ? item.size : 1;
    }
    // Alto de los interruptores: filas de 2; una fila es grande (90) si alguno de los dos lo es.
    // Nunca menos que la columna de botones redondos (2 x 70 + 8).
    readonly property real togglesHeight: {
        let h = 0;
        for (let i = 0; i < activeToggles.length; i += 2) {
            const big = activeToggles[i].size >= 2 || (activeToggles[i + 1]?.size ?? 1) >= 2;
            h += (big ? 90 : 70) + (i > 0 ? 8 : 0);
        }
        return Math.max(148, h);
    }
    readonly property real powerTop: togglesHeight + 12
    readonly property real powerHeight: 92
    readonly property real cardsTop: powerTop + powerHeight + 10
    function cardOffset(id: string): real {
        let offset = 0;
        for (let i = 0; i < activeControls.length; ++i) {
            const item = activeControls[i];
            if (item.id === id) return offset;
            if (cardIds.includes(item.id))
                offset += (item.size >= 2 ? 102 : 75) + 10;
        }
        return offset;
    }
    readonly property real cardsHeight: {
        let height = 0;
        for (let i = 0; i < activeControls.length; ++i) {
            const item = activeControls[i];
            if (cardIds.includes(item.id))
                height += (item.size >= 2 ? 102 : 75) + 10;
        }
        return height > 0 ? height - 10 : 0;
    }
    readonly property real notificationTop: cardsTop + cardsHeight + 12
    readonly property int notificationControlHeight: controlSize("notifications") >= 2 ? Config.notificationHistoryHeight : Math.min(100, Config.notificationHistoryHeight)
    // Alto que necesita el contenido: la isla lo usa para no sobrar ni recortar
    readonly property real preferredHeight: (hasControl("notifications") ? notificationTop + notificationControlHeight : notificationTop - 12) + 4

    focus: Overlay.mode === "control"
    // Teclado: con el panel recién abierto, flechas o Tab llevan al primer control; luego cada
    // control pasa el foco con las flechas (KeyButton / SettingCard) y Esc cierra.
    Keys.onDownPressed: KeyNav.move(root, true)
    Keys.onRightPressed: KeyNav.move(root, true)
    Keys.onUpPressed: KeyNav.move(root, false)
    Keys.onLeftPressed: KeyNav.move(root, false)
    Keys.onEscapePressed: Overlay.close()

    // ===== Interruptores rápidos (arriba) =====
    Item {
        id: toggles
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.togglesHeight

        // Columna derecha: 2 botones redondos (lock + night light)
        Column {
            id: roundCol
            anchors.right: parent.right
            anchors.top: parent.top
            width: 70
            spacing: 8

            RoundBtn {
                glyph: "lock"
                onClicked: {
                    Overlay.close();
                    LockScreen.lock();
                }
            }
            RoundBtn {
                glyph: "dark_mode"
                accent: Theme.mauve
                on: Quick.nightLight
                onClicked: Quick.toggleNightLight()
            }
        }

        // La rejilla respeta el orden y la selección del editor de Control Center.
        Grid {
            id: grid
            anchors.left: parent.left
            anchors.right: roundCol.left
            anchors.rightMargin: 10
            anchors.top: parent.top
            columns: 2
            rowSpacing: 8
            columnSpacing: 8

            readonly property real cellW: (width - columnSpacing) / 2

            Repeater {
                model: root.activeToggles
                BigToggle {
                    required property var modelData
                    width: grid.cellW
                    height: modelData.size >= 2 ? 90 : 70
                    glyph: modelData.id === "wifi" ? (Net.wifiEnabled ? "wifi" : "wifi_off") : modelData.id === "focus" ? (Quick.dnd ? "do_not_disturb_on" : "do_not_disturb_off") : modelData.id === "bluetooth" ? "bluetooth" : modelData.id === "keys" ? "keyboard" : "sports_esports"
                    title: modelData.id === "gameMode" ? I18n.t("Game Mode") : modelData.id === "wifi" ? I18n.t("Wi-Fi") : modelData.id === "bluetooth" ? I18n.t("Bluetooth") : modelData.id === "keys" ? I18n.t("Show keys") : I18n.t("Focus")
                    subtitle: modelData.id === "wifi" ? (Net.type === "wifi" ? (Net.connectedSsid || Net.name || I18n.t("On")) : (Net.wifiEnabled ? (Net.type === "ethernet" ? I18n.t("Ethernet") : I18n.t("On")) : I18n.t("Off"))) : modelData.id === "bluetooth" ? (Bluetooth.enabled ? (Bluetooth.connectedCount > 0 ? Bluetooth.connectedCount + I18n.t(" connected") + (Bluetooth.connectedCount > 1 ? "s" : "") : I18n.t("On")) : I18n.t("Off")) : modelData.id === "focus" ? (Quick.dnd ? I18n.t("On") : I18n.t("Off")) : modelData.id === "keys" ? (KeyCast.active ? I18n.t("On") : I18n.t("Off")) : (Quick.gameMode ? I18n.t("On") : I18n.t("Off"))
                    accent: modelData.id === "focus" ? Theme.peach : modelData.id === "bluetooth" ? Theme.blue : modelData.id === "gameMode" ? Theme.yellow : modelData.id === "keys" ? Theme.red : Theme.green
                    on: modelData.id === "wifi" ? Net.wifiEnabled : modelData.id === "bluetooth" ? Bluetooth.enabled : modelData.id === "focus" ? Quick.dnd : modelData.id === "keys" ? KeyCast.active : Quick.gameMode
                    splitAction: modelData.id === "wifi" || modelData.id === "bluetooth"
                    onClicked: {
                        if (modelData.id === "wifi") Net.toggleWifi();
                        else if (modelData.id === "bluetooth") Bluetooth.toggle();
                        else if (modelData.id === "focus") Quick.toggleDnd();
                        else if (modelData.id === "keys") KeyCast.toggle();
                        else Quick.toggleGameMode();
                    }
                    // Wi-Fi y Bluetooth abren su propio panel de la isla (como Sound y Display)
                    onDetailsClicked: Overlay.mode = modelData.id
                }
            }
        }
    }

    // ===== Perfiles de energía =====
    Rectangle {
        id: powerPanel
        anchors.left: parent.left
        anchors.right: parent.right
        y: root.powerTop
        height: root.powerHeight
        radius: 16
        color: Theme.panelCard

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.top: parent.top
            anchors.topMargin: 10
            text: I18n.t("Power mode")
            color: Theme.secondaryText
            font.family: Theme.bodyFontFamily
            font.pixelSize: Theme.fontPx((11) * root.uiScale)
            font.bold: true
        }

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 8
            spacing: 4

            Repeater {
                model: [
                    { id: "turbo", title: I18n.t("Turbo"), icon: "rocket_launch", accent: Theme.peach },
                    { id: "balanced", title: I18n.t("Performance"), icon: "speed", accent: Theme.green },
                    { id: "silent", title: I18n.t("Silent"), icon: "volume_off", accent: Theme.blue }
                ]

                delegate: Rectangle {
                    id: profileChip
                    required property var modelData
                    width: (powerPanel.width - 24) / 3
                    height: 42
                    radius: 14
                    color: PowerProfiles.mode === modelData.id ? modelData.accent : Theme.surface0

                    Row {
                        anchors.centerIn: parent
                        spacing: 4
                        Text {
                            text: profileChip.modelData.icon
                            color: PowerProfiles.mode === profileChip.modelData.id ? Theme.panelBg : profileChip.modelData.accent
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: Theme.iconPx(16)
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: profileChip.modelData.title
                            color: PowerProfiles.mode === profileChip.modelData.id ? Theme.panelBg : Theme.text
                            font.family: Theme.bodyFontFamily
                            font.pixelSize: Theme.fontPx((11) * root.uiScale)
                            font.bold: PowerProfiles.mode === profileChip.modelData.id
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PowerProfiles.setMode(profileChip.modelData.id)
                    }
                    KeyButton {
                        radius: profileChip.radius
                        onActivated: PowerProfiles.setMode(profileChip.modelData.id)
                    }
                }
            }
        }
    }

    // ===== Cards de Sound / Display (clic -> subpágina) =====
    SettingCard {
        id: soundCard
        y: root.cardsTop + root.cardOffset("sound")
        anchors.left: parent.left
        anchors.right: parent.right
        visible: root.hasControl("sound")
        rowSize: root.controlSize("sound")
        label: I18n.t("Sound")
        sliderGlyph: Audio.muted ? "volume_off" : "volume_up"
        sliderValue: Math.min(1, Audio.volume)
        onSliderMoved: v => Audio.setVolume(v)
        onSliderIconTapped: Audio.toggleMute()
        onOpened: Overlay.mode = "sound"
    }

    SettingCard {
        id: displayCard
        y: root.cardsTop + root.cardOffset("display")
        anchors.left: parent.left
        anchors.right: parent.right
        visible: root.hasControl("display")
        rowSize: root.controlSize("display")
        label: I18n.t("Display")
        sliderGlyph: "brightness_6"
        sliderAccent: Theme.peach
        sliderValue: Brightness.value
        sliderEnabled: Brightness.available
        onSliderMoved: v => Brightness.setValue(v)
        onOpened: Overlay.mode = "display"
    }

    RecordCard {
        y: root.cardsTop + root.cardOffset("record")
        anchors.left: parent.left
        anchors.right: parent.right
        visible: root.hasControl("record")
        rowSize: root.controlSize("record")
    }


    // ===== Notificaciones =====
    Rectangle {
        id: notificationPanel
        anchors.left: parent.left
        anchors.right: parent.right
        y: root.notificationTop
        height: Math.max(0, Math.min(root.notificationControlHeight, parent.height - y))
        visible: root.hasControl("notifications")
        radius: 18
        color: Qt.rgba(1, 1, 1, 0.04)

        // Cabecera
        Text {
            font.family: Theme.bodyFontFamily
            id: notifTitle
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.topMargin: 12
            anchors.leftMargin: 16
            text: I18n.t("Notifications")
            color: Theme.secondaryText
            font.pixelSize: Theme.fontPx((11) * root.uiScale)
            font.bold: true
        }
        Text {
            font.family: Theme.bodyFontFamily
            anchors.verticalCenter: notifTitle.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 16
            text: I18n.t("Clear")
            color: clearMouse.containsMouse ? "#ffffff" : Theme.overlay1
            font.pixelSize: Theme.fontPx((11) * root.uiScale)
            visible: Notifs.activeCount > 0
            MouseArea {
                id: clearMouse
                anchors.fill: parent
                anchors.margins: -6
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.clearAll()
            }
            KeyButton {
                radius: 6
                onActivated: Notifs.clearAll()
            }
        }

        // Vacío
        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 10
            visible: Notifs.activeCount === 0
            spacing: 6
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "notifications_off"
                color: Theme.tertiaryText
                font.family: "Material Symbols Rounded"
                font.pixelSize: Theme.iconPx(34 * root.uiScale)
            }
            Text {
                font.family: Theme.bodyFontFamily
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("You're all caught up")
                color: Theme.tertiaryText
                font.pixelSize: Theme.fontPx((12) * root.uiScale)
            }
        }

        // Lista
        ListView {
            anchors.top: notifTitle.bottom
            anchors.topMargin: 8
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            anchors.bottomMargin: 8
            clip: true
            spacing: 4
            visible: Notifs.activeCount > 0
            model: Notifs.list ? Notifs.list.values : []
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: nItem
                required property var modelData
                width: ListView.view.width
                // Una línea por campo: los saltos de línea del cuerpo desbordaban la fila
                readonly property string summaryLine: root.oneLine(modelData.summary)
                readonly property string bodyLine: Config.notificationShowBody ? root.oneLine(modelData.body) : ""
                height: Math.max(Math.round(50 * root.uiScale), nText.implicitHeight + Math.round(16 * root.uiScale))
                radius: 12
                color: Qt.rgba(1, 1, 1, nHover.containsMouse ? 0.08 : 0.04)
                Behavior on color {
                    ColorAnimation {
                        duration: Theme.hoverDuration
                    }
                }

                // Hover y clic de la fila (el botón de descartar va encima y conserva su clic)
                MouseArea {
                    id: nHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifs.activate(nItem.modelData)
                }
                KeyButton {
                    radius: nItem.radius
                    onActivated: Notifs.activate(nItem.modelData)
                    Keys.onDeletePressed: nItem.modelData.dismiss()
                }

                Column {
                    id: nText
                    anchors.left: parent.left
                    anchors.right: nClose.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 1

                    Text {
                        font.family: Theme.bodyFontFamily
                        width: parent.width
                        text: nItem.modelData.appName || I18n.t("Notification")
                        color: Theme.mauve
                        font.pixelSize: Theme.fontPx((11) * root.uiScale)
                        font.bold: true
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                    Text {
                        font.family: Theme.bodyFontFamily
                        width: parent.width
                        text: nItem.summaryLine || nItem.bodyLine
                        color: "#ffffff"
                        font.pixelSize: Theme.fontPx((12) * root.uiScale)
                        elide: Text.ElideRight
                    }
                    Text {
                        font.family: Theme.bodyFontFamily
                        width: parent.width
                        text: nItem.summaryLine.length > 0 ? nItem.bodyLine : ""
                        color: Theme.secondaryText
                        font.pixelSize: Theme.fontPx((11) * root.uiScale)
                        elide: Text.ElideRight
                        visible: text.length > 0 && text !== nItem.summaryLine
                    }
                }

                Text {
                    id: nClose
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: "close"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 16
                    color: nCloseMouse.containsMouse ? Theme.red : Theme.tertiaryText
                    MouseArea {
                        id: nCloseMouse
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: nItem.modelData.dismiss()
                    }
                }
            }
        }
    }

    // Texto en una sola línea (sin saltos ni espacios repetidos) para filas de altura fija
    function oneLine(s): string {
        return String(s || "").replace(/\s+/g, " ").trim();
    }

    // ================= Sub-componentes =================

    // Icono (Material Symbols Rounded)
    component Icon: Text {
        property real px: 18
        font.family: "Material Symbols Rounded"
        font.pixelSize: px
        verticalAlignment: Text.AlignVCenter
    }

    // Interruptor grande: badge redondo + título + subtítulo
    component BigToggle: Rectangle {
        id: bt
        property string glyph: ""
        property string title: ""
        property string subtitle: ""
        property bool on: false
        property color accent: Theme.green
        property bool splitAction: false
        signal clicked
        signal detailsClicked

        height: 70
        radius: 20
        color: on ? Qt.rgba(bt.accent.r, bt.accent.g, bt.accent.b, btMouse.containsMouse ? 0.26 : 0.16) : (btMouse.containsMouse ? Theme.panelCardHi : Theme.panelCard)
        Behavior on color {
            ColorAnimation {
                duration: Theme.hoverDuration
            }
        }

        Rectangle {
            id: badge
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.verticalCenter: parent.verticalCenter
            width: 48
            height: 48
            radius: 24
            color: bt.on ? bt.accent : Theme.panelCardHi
            Behavior on color {
                ColorAnimation {
                    duration: Theme.hoverDuration
                }
            }
            Icon {
                anchors.centerIn: parent
                text: bt.glyph
                px: 20
                color: bt.on ? Theme.islandBg : Theme.secondaryText
            }
        }
        Column {
            anchors.left: badge.right
            anchors.right: parent.right
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                font.family: Theme.bodyFontFamily
                width: parent.width
                text: bt.title
                color: "#ffffff"
                font.pixelSize: Theme.fontPx((12) * root.uiScale)
                font.bold: true
                elide: Text.ElideRight
            }
            Text {
                font.family: Theme.bodyFontFamily
                width: parent.width
                text: bt.subtitle
                color: Theme.secondaryText
                font.pixelSize: Theme.fontPx((11) * root.uiScale)
                elide: Text.ElideRight
            }
        }
        MouseArea {
            id: btMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                const dx = mouse.x - (badge.x + badge.width / 2);
                const dy = mouse.y - (badge.y + badge.height / 2);
                const insideBadge = dx * dx + dy * dy <= (badge.width / 2) * (badge.height / 2);
                if (bt.splitAction && !insideBadge)
                    bt.detailsClicked();
                else
                    bt.clicked();
            }
        }
        KeyButton {
            radius: bt.radius
            hasAlt: bt.splitAction
            onActivated: bt.clicked()
            onAltActivated: bt.detailsClicked()
        }
    }

    // Botón redondo (lock, night light)
    component RoundBtn: Rectangle {
        id: rb
        property string glyph: ""
        property bool on: false
        property color accent: Theme.green
        signal clicked

        width: 70
        height: 70
        radius: height / 2
        color: on ? rb.accent : (rbMouse.containsMouse ? Theme.panelCardHi : Theme.panelCard)
        Behavior on color {
            ColorAnimation {
                duration: Theme.hoverDuration
            }
        }
        Icon {
            anchors.centerIn: parent
            text: rb.glyph
            px: 22
            color: rb.on ? Theme.islandBg : Theme.text
        }
        MouseArea {
            id: rbMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: rb.clicked()
        }
        KeyButton {
            radius: rb.radius
            onActivated: rb.clicked()
        }
    }
}
