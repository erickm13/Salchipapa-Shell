pragma ComponentBehavior: Bound
// Bienvenida y guía (ventana propia, centrada): sale sola la primera vez que se entra tras instalar
// (install.sh deja la marca ~/.local/state/salchipapa-shell/welcome; ver Overlay.welcome) y se cierra
// para siempre al terminarla o cerrarla. Cada página explica una parte de la shell con sus atajos y,
// si tiene, un botón "Try it" que abre esa parte de verdad: la guía se esconde mientras tanto y
// vuelve a la misma página al cerrar el panel. Para volver a verla: `qs ipc call salchipapa-welcome open`.
import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

FloatingWindow {
    id: win

    readonly property ShellScreen openScreen: Quickshell.screens.find(s => s.name === Overlay.primaryMonitor) ?? Quickshell.screens[0]
    // Diseñada a 760×470; se amplía como Ajustes y se reduce si la pantalla no da
    readonly property real uiScale: Math.min(1.3, (openScreen.width - 96) / 760, (openScreen.height - 144) / 470)

    title: "Salchipapa Welcome"
    screen: openScreen
    color: "transparent"
    implicitWidth: Math.round(760 * uiScale)
    implicitHeight: Math.round(470 * uiScale)
    // Escondida mientras se prueba un panel (isla o Ajustes); vuelve al cerrarlo
    property bool trying: false
    visible: !trying || (Overlay.mode === "" && !Overlay.settings)
    onVisibleChanged: if (visible) {
        trying = false;
        content.forceActiveFocus();
        // Al volver de "Pruébalo": un instante sin aceptar Esc (la tecla que cerró el panel no
        // cierra también la guía) y traer la ventana al frente
        justBack = true;
        backTimer.restart();
        focusProc.exec(["hyprctl", "dispatch", "hl.dsp.focus({ window = \"title:^Salchipapa Welcome$\" })"]);
    }
    property bool justBack: false
    Timer {
        id: backTimer
        interval: 400
        onTriggered: win.justBack = false
    }
    Process {
        id: focusProc
    }

    property int page: Math.min(Overlay.welcomeStart, pages.length - 1)
    // Herramientas instaladas (para la página "Your tools"): solo las que existen en este equipo
    property var installed: []

    // Primera página: idioma, tema de colores y mascota
    property var schemes: [] // [{ name, swatches: [color] }] de shell/themes/schemes.json
    property string currentScheme: ""
    function applyScheme(name: string): void {
        currentScheme = name;
        schemeApply.exec([Quickshell.shellDir + "/../scripts/apply-colors.sh", "scheme", name]);
    }
    Process {
        running: true
        command: ["cat", Quickshell.shellDir + "/themes/schemes.json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    win.schemes = Object.keys(data).filter(n => n !== "dynamic").sort().map(name => {
                        const c = data[name][Object.keys(data[name])[0]];
                        return { name: name, swatches: ["primary", "secondary", "tertiary"].map(r => c[r] ? "#" + c[r] : "#555555") };
                    });
                } catch (e) {
                    win.schemes = [];
                }
            }
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "cat \"$HOME/.local/state/salchipapa-shell/scheme\" 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: win.currentScheme = text.trim()
        }
    }
    Process {
        id: schemeApply
    }

    readonly property var tools: [
        { cmd: "foot", name: "foot", what: I18n.t("Terminal"), keys: "Super Return" },
        { cmd: "yazi", name: "yazi", what: I18n.t("Files in the terminal"), keys: "Super E" },
        { cmd: "thunar", name: "Thunar", what: I18n.t("Files (graphical)"), keys: "Super Alt E" },
        { cmd: "firefox", name: "Firefox", what: I18n.t("Browser"), keys: "Super B" },
        { cmd: "btop", name: "btop", what: I18n.t("Processes and resources"), keys: "Ctrl Shift Esc" },
        { cmd: "herdr", name: "herdr", what: I18n.t("Terminal multiplexer"), keys: "Super Shift Return" },
        { cmd: "nvim", name: "Neovim", what: I18n.t("Editor"), keys: "" },
        { cmd: "lazygit", name: "lazygit", what: I18n.t("Git in the terminal"), keys: "" },
        { cmd: "code", name: "VS Code", what: I18n.t("Editor"), keys: "Super C" },
        { cmd: "spotify", name: "Spotify", what: I18n.t("Music"), keys: "Super M" },
        { cmd: "vesktop", name: "Vesktop", what: I18n.t("Discord"), keys: "Super D" }
    ]

    readonly property var pages: [
        {
            icon: "waving_hand", title: I18n.t("Welcome to Salchipapa Shell"),
            body: I18n.t("A Hyprland desktop built around the Dynamic Island, the pill at the top of the screen. Set it up below, then the guide shows you its parts; \"Try it\" opens each one for real."),
            hints: [{ k: "← →", t: I18n.t("navigate") }, { k: "Esc", t: I18n.t("close the guide") }], action: "", setup: true
        },
        {
            icon: "pill", title: I18n.t("The Dynamic Island"),
            body: I18n.t("Hover it to expand it: workspaces, clock, the active window, music, network, battery and volume. It also peeks on its own when a song changes, the volume moves or a notification arrives. Everything else in this guide opens inside it."),
            hints: [{ k: "Super 1-0", t: I18n.t("go to a workspace") }, { k: "Super Q", t: I18n.t("close a window") }], action: ""
        },
        {
            icon: "search", title: I18n.t("Launcher"),
            body: I18n.t("Apps, commands, files and web searches from one box. Type to filter, Enter to open."),
            hints: [{ k: "Super Space", t: I18n.t("open") }], action: "launcher"
        },
        {
            icon: "toggle_on", title: I18n.t("Control center"),
            body: I18n.t("Wi-Fi, Bluetooth, sound, displays, night light, power profiles and screen recording, plus your notifications."),
            hints: [{ k: "Super N", t: I18n.t("open") }, { k: "Ctrl Alt C", t: I18n.t("clear notifications") }], action: "control"
        },
        {
            icon: "music_note", title: I18n.t("Music"),
            body: I18n.t("What is playing in any player (Spotify, the browser…), with synced lyrics and a visualizer. The media keys work everywhere, and the island shows the song for a moment when it changes."),
            hints: [{ k: "Super A", t: I18n.t("music panel") }, { k: "Ctrl Super Space", t: I18n.t("play / pause") }, { k: "Ctrl Super = -", t: I18n.t("next / previous") }],
            action: "music"
        },
        {
            icon: "palette", title: I18n.t("Themes"),
            body: I18n.t("Switch the colors of the whole desktop: the shell, borders, GTK and Qt apps, folder icons, terminals and editors, most of them live. Each wallpaper can bring its own theme."),
            hints: [{ k: "Super T", t: I18n.t("themes") }], action: "themes"
        },
        {
            icon: "wallpaper", title: I18n.t("Adding wallpapers"),
            body: I18n.t("Put your images in ~/Pictures/Wallpapers/<theme>/, for example ~/Pictures/Wallpapers/gruvbox/. The folder decides which theme the wallpaper brings when you pick it. Open the picker with Super+W; ↑ ↓ change the theme of the selected one and move the file for you. wallhaven.cc is a good place to find them. Animated ones come from Wallpaper Engine if linux-wallpaperengine is installed."),
            hints: [{ k: "Super W", t: I18n.t("wallpapers") }], action: "wallpaper"
        },
        {
            icon: "bolt", title: I18n.t("Everyday tools"),
            body: I18n.t("Clipboard history, an emoji picker, screenshots (hover a window or drag a region), screen recording and a performance monitor. The power menu lives in the island too."),
            hints: [{ k: "Super V", t: I18n.t("clipboard") }, { k: "Super .", t: I18n.t("emoji") }, { k: "Super Shift S", t: I18n.t("screenshot") }, { k: "Super Shift Esc", t: I18n.t("performance") }],
            action: "clipboard"
        },
        {
            icon: "apps", title: I18n.t("Your tools"), body: "", tools: true,
            hints: [{ k: "Super /", t: I18n.t("every shortcut, searchable") }], action: "binds"
        },
        {
            icon: "settings", title: I18n.t("Make it yours"),
            body: I18n.t("Settings has everything else: appearance, the island, displays, the lock screen, login and boot themes, and which shortcuts the glossary shows. That's it, enjoy!"),
            hints: [{ k: "Super I", t: I18n.t("settings") }, { k: "Super Backspace", t: I18n.t("lock") }], action: "settings"
        }
    ]
    readonly property var current: pages[page]

    function tryIt(): void {
        const a = current.action;
        if (a === "")
            return;
        trying = true;
        if (a === "settings")
            Overlay.toggleSettings();
        else
            Overlay.mode = a;
    }
    function next(): void {
        if (page < pages.length - 1)
            page++;
        else
            Overlay.finishWelcome();
    }
    function back(): void {
        if (page > 0)
            page--;
    }

    Process {
        running: true
        command: ["sh", "-c", "for c in \"$@\"; do command -v \"$c\" >/dev/null && echo \"$c\"; done", "sh"].concat(win.tools.map(t => t.cmd))
        stdout: StdioCollector {
            onStreamFinished: win.installed = text.split("\n").filter(l => l !== "")
        }
    }

    Rectangle {
        id: content
        anchors.fill: parent
        radius: Theme.radiusLarge
        color: Theme.panelBg
        border.color: Theme.islandBorder
        border.width: 1
        focus: true

        Keys.onLeftPressed: win.back()
        Keys.onRightPressed: win.next()
        Keys.onReturnPressed: win.next()
        Keys.onEnterPressed: win.next()
        Keys.onEscapePressed: event => {
            if (!event.isAutoRepeat && !win.justBack)
                Overlay.finishWelcome();
        }

        Item {
            anchors.fill: parent
            anchors.margins: Math.round(32 * win.uiScale)

            // Cabecera: icono grande de la página + título
            Row {
                id: head
                spacing: Math.round(16 * win.uiScale)
                Rectangle {
                    width: Math.round(56 * win.uiScale)
                    height: width
                    radius: Theme.radiusMedium
                    color: Theme.selectedFill
                    Text {
                        anchors.centerIn: parent
                        text: win.current.icon
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: Math.round(30 * win.uiScale)
                        color: Theme.green
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text {
                        text: (win.page + 1) + " / " + win.pages.length
                        color: Theme.tertiaryText
                        font.family: Theme.bodyFontFamily
                        font.pixelSize: Math.round(Theme.fontPx(12) * win.uiScale)
                    }
                    Text {
                        text: win.current.title
                        color: "#ffffff"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: Math.round(Theme.fontPx(24) * win.uiScale)
                        font.bold: true
                    }
                }
            }

            // La mascota de la isla, paseando por la esquina de arriba a la derecha
            Item {
                id: walkArea
                anchors.right: parent.right
                anchors.top: parent.top
                width: Math.round(150 * win.uiScale)
                height: Math.round(48 * win.uiScale)
                readonly property int size: Math.round(48 * win.uiScale)
                property int dir: -1
                AnimatedSprite {
                    id: mascot
                    width: walkArea.size
                    height: walkArea.size
                    anchors.bottom: parent.bottom
                    x: walkArea.width - width
                    source: "../assets/mascot/salchipapa.png"
                    frameWidth: 12
                    frameHeight: 12
                    frameCount: 4
                    frameDuration: 150
                    interpolate: false
                    smooth: false
                    running: win.visible
                    transform: Scale {
                        origin.x: walkArea.size / 2
                        xScale: walkArea.dir
                    }
                }
                SequentialAnimation {
                    running: win.visible
                    loops: Animation.Infinite
                    ScriptAction { script: walkArea.dir = -1 }
                    NumberAnimation { target: mascot; property: "x"; to: 0; duration: 3200 }
                    PauseAnimation { duration: 700 }
                    ScriptAction { script: walkArea.dir = 1 }
                    NumberAnimation { target: mascot; property: "x"; to: walkArea.width - walkArea.size; duration: 3200 }
                    PauseAnimation { duration: 700 }
                }
            }

            // Primera página: elegir idioma, tema y mascota sin ir a Ajustes
            Column {
                visible: win.current.setup === true
                anchors.top: body.bottom
                anchors.topMargin: Math.round(18 * win.uiScale)
                width: parent.width
                spacing: Math.round(10 * win.uiScale)

                component Choice: Rectangle {
                    id: choice
                    property string label
                    property bool on: false
                    property var dots: []
                    signal picked
                    width: choiceRow.implicitWidth + Math.round(22 * win.uiScale)
                    height: Math.round(32 * win.uiScale)
                    radius: Theme.radiusSmall
                    color: on ? Theme.selectedFill : (choiceMouse.containsMouse ? Theme.panelCardHi : Theme.panelCard)
                    border.width: on ? 1 : 0
                    border.color: Theme.green
                    Row {
                        id: choiceRow
                        anchors.centerIn: parent
                        spacing: Math.round(6 * win.uiScale)
                        Repeater {
                            model: choice.dots
                            delegate: Rectangle {
                                required property string modelData
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.round(9 * win.uiScale)
                                height: width
                                radius: width / 2
                                color: modelData
                            }
                        }
                        Text {
                            text: choice.label
                            color: choice.on ? Theme.green : Theme.text
                            font.family: Theme.bodyFontFamily
                            font.pixelSize: Math.round(Theme.fontPx(13) * win.uiScale)
                        }
                    }
                    MouseArea {
                        id: choiceMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: choice.picked()
                    }
                }
                component SetupRow: Item {
                    id: setupRow
                    property string label
                    default property alias choices: choicesRow.data
                    width: parent.width
                    height: Math.max(Math.round(34 * win.uiScale), choicesRow.height)
                    Text {
                        y: Math.round(8 * win.uiScale)
                        width: Math.round(130 * win.uiScale)
                        text: setupRow.label
                        color: Theme.secondaryText
                        font.family: Theme.bodyFontFamily
                        font.pixelSize: Math.round(Theme.fontPx(13) * win.uiScale)
                    }
                    // Flow: si no caben (p. ej. muchos temas), pasan a la línea siguiente
                    Flow {
                        id: choicesRow
                        x: Math.round(130 * win.uiScale)
                        width: parent.width - x
                        spacing: Math.round(6 * win.uiScale)
                    }
                }

                SetupRow {
                    label: I18n.t("Language")
                    Repeater {
                        model: [
                            { value: "auto", label: I18n.t("Auto") + " (" + (I18n.systemLanguage === "es" ? "Español" : "English") + ")" },
                            { value: "en", label: "English" },
                            { value: "es", label: "Español" }
                        ]
                        delegate: Choice {
                            required property var modelData
                            label: modelData.label
                            on: (Config.opt.language || "auto") === modelData.value
                            onPicked: Config.opt.language = modelData.value
                        }
                    }
                }
                SetupRow {
                    label: I18n.t("Color theme")
                    Repeater {
                        model: win.schemes
                        delegate: Choice {
                            required property var modelData
                            label: modelData.name
                            dots: modelData.swatches
                            on: win.currentScheme === modelData.name
                            onPicked: win.applyScheme(modelData.name)
                        }
                    }
                }
                SetupRow {
                    label: I18n.t("Mascot")
                    Choice {
                        label: I18n.t("Walks in the island")
                        on: Config.mascotEnabled
                        onPicked: Config.opt.mascotEnabled = !Config.mascotEnabled
                    }
                }
            }

            // Cuerpo: texto, o la lista de herramientas instaladas
            Text {
                id: body
                visible: !win.current.tools
                anchors.top: head.bottom
                anchors.topMargin: Math.round(22 * win.uiScale)
                width: parent.width
                text: win.current.body
                wrapMode: Text.Wrap
                lineHeight: 1.25
                color: Theme.text
                font.family: Theme.bodyFontFamily
                font.pixelSize: Math.round(Theme.fontPx(15) * win.uiScale)
            }
            Grid {
                visible: win.current.tools === true
                anchors.top: head.bottom
                anchors.topMargin: Math.round(20 * win.uiScale)
                width: parent.width
                columns: 3
                columnSpacing: Math.round(10 * win.uiScale)
                rowSpacing: Math.round(6 * win.uiScale)
                Repeater {
                    model: win.tools.filter(t => win.installed.includes(t.cmd))
                    delegate: Rectangle {
                        id: tool
                        required property var modelData
                        width: (parent.width - 2 * Math.round(10 * win.uiScale)) / 3
                        height: Math.round(38 * win.uiScale)
                        radius: Theme.radiusSmall
                        color: Theme.panelCard
                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: Math.round(12 * win.uiScale)
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                text: tool.modelData.name
                                color: "#ffffff"
                                font.family: Theme.bodyFontFamily
                                font.pixelSize: Math.round(Theme.fontPx(13) * win.uiScale)
                                font.bold: true
                            }
                            Text {
                                text: tool.modelData.what
                                color: Theme.secondaryText
                                font.family: Theme.bodyFontFamily
                                font.pixelSize: Math.round(Theme.fontPx(11) * win.uiScale)
                            }
                        }
                        KeyHints {
                            anchors.right: parent.right
                            anchors.rightMargin: Math.round(10 * win.uiScale)
                            anchors.verticalCenter: parent.verticalCenter
                            size: 10 * win.uiScale
                            hints: tool.modelData.keys !== "" ? [{ k: tool.modelData.keys }] : []
                        }
                    }
                }
            }

            KeyHints {
                anchors.bottom: footer.top
                anchors.bottomMargin: Math.round(22 * win.uiScale)
                size: 12 * win.uiScale
                hints: win.current.hints
            }

            // Pie: puntos de progreso, "Try it", atrás / siguiente
            Item {
                id: footer
                anchors.bottom: parent.bottom
                width: parent.width
                height: Math.round(40 * win.uiScale)

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Repeater {
                        model: win.pages.length
                        delegate: Rectangle {
                            required property int index
                            width: index === win.page ? 18 : 7
                            height: 7
                            radius: 4
                            color: index === win.page ? Theme.green : Theme.alpha(Theme.text, 25)
                            Behavior on width {
                                NumberAnimation { duration: 150 }
                            }
                        }
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Math.round(10 * win.uiScale)

                    component Btn: Rectangle {
                        id: btn
                        property string label
                        property bool primary: false
                        signal clicked
                        width: lbl.implicitWidth + Math.round(32 * win.uiScale)
                        height: Math.round(38 * win.uiScale)
                        radius: Theme.radiusSmall
                        color: primary ? Theme.green : (area.containsMouse ? Theme.panelCardHi : Theme.panelCard)
                        Text {
                            id: lbl
                            anchors.centerIn: parent
                            text: btn.label
                            color: btn.primary ? Theme.crust : "#ffffff"
                            font.family: Theme.bodyFontFamily
                            font.pixelSize: Math.round(Theme.fontPx(14) * win.uiScale)
                            font.bold: btn.primary
                        }
                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: btn.clicked()
                        }
                    }

                    Btn {
                        visible: win.page > 0
                        label: I18n.t("Back")
                        onClicked: win.back()
                    }
                    Btn {
                        visible: win.current.action !== ""
                        label: I18n.t("Try it")
                        onClicked: win.tryIt()
                    }
                    Btn {
                        primary: true
                        label: win.page < win.pages.length - 1 ? I18n.t("Next") : I18n.t("Finish")
                        onClicked: win.next()
                    }
                }
            }
        }
    }
}
