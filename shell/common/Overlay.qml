pragma Singleton
// Estado compartido de los "modos overlay" de la isla (launcher / selector de temas)
// y los atajos globales que los abren. La UI vive DENTRO de la Dynamic Island.
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    // "" = nada; el resto son overlays que se muestran dentro de la isla.
    property string mode: ""
    // Acción que el menú de energía debe pedir confirmar nada más abrirse ("reboot", "poweroff",
    // "logout"); la pone el launcher y la consume PowerMenu
    property string powerRequest: ""

    // Panel de ajustes (ventana propia, no es un modo de la isla). La ventana se crea al abrirlo
    // (shell.qml), con el tamaño del monitor enfocado en ese momento; la categoría se recuerda aquí.
    property bool settings: false
    property string settingsMonitor: ""
    property int settingsCategory: 0
    // Sube al cambiar ~/.face desde Ajustes: las imágenes que la muestran la recargan (sin caché)
    property int faceVersion: 0
    // Índice del buscador de ajustes ([{ cat, label }]): se arma la primera vez que se abre el panel
    property var settingsIndex: []
    // Ajustes: mostrar también las subsecciones plegadas (al indexar para el buscador y al abrir un resultado)
    property bool settingsRevealAll: false

    // Monitor principal (isla cuando no va en todos, Display > Primary monitor): el elegido en
    // ajustes si está conectado; si no, el del workspace 1; si no, el primero. Nunca el enfocado:
    // un workspace 1 vacío deja de existir al cambiar de workspace y la isla seguía al foco.
    readonly property string primaryMonitor: {
        const names = Hyprland.monitors.values.map(m => m.name);
        if (Config.primaryMonitor !== "" && names.includes(Config.primaryMonitor))
            return Config.primaryMonitor;
        return Hyprland.workspaces.values.find(w => w.id === 1)?.monitor?.name ?? names[0] ?? "";
    }

    function toggleSettings(): void {
        if (!settings)
            settingsMonitor = Hyprland.focusedMonitor?.name ?? "";
        settings = !settings;
    }

    function close(): void {
        mode = "";
    }

    // Bienvenida y guía (designs/Welcome.qml): sale si install.sh dejó la marca y, al terminarla o
    // cerrarla, se borra la marca para que no vuelva a salir. Reabrir: `qs ipc call salchipapa-welcome open`
    property bool welcome: false
    readonly property string welcomeMarker: Quickshell.env("HOME") + "/.local/state/salchipapa-shell/welcome"
    function finishWelcome(): void {
        welcome = false;
        welcomeDone.exec(["rm", "-f", welcomeMarker]);
    }
    Process {
        running: true
        command: ["test", "-f", root.welcomeMarker]
        onExited: code => {
            if (code === 0)
                root.welcome = true;
        }
    }
    Process {
        id: welcomeDone
    }
    // Página con la que se abre (openAt): la lee Welcome.qml al crearse
    property int welcomeStart: 0
    IpcHandler {
        target: "salchipapa-welcome"
        // Siempre se recrea (aunque ya estuviera abierta u oculta tras "Pruébalo"): sale en el
        // workspace actual, al frente y sin paneles abiertos encima
        function open(): void {
            openAt(0);
        }
        function openAt(page: int): void {
            root.close();
            root.settings = false;
            root.welcome = false;
            root.welcomeStart = Math.max(0, page);
            root.welcome = true;
        }
        function close(): void {
            root.welcome = false;
        }
    }

    // Abrir Ajustes en una sección desde fuera: `qs ipc call salchipapa-settings open <n>`
    // (n = posición en la barra lateral, desde 0) y `… close`
    IpcHandler {
        target: "salchipapa-settings"
        function open(category: int): void {
            root.settingsCategory = Math.max(0, category);
            if (!root.settings)
                root.toggleSettings();
        }
        function close(): void {
            root.settings = false;
        }
    }

    GlobalShortcut {
        appid: "salchipapa"
        name: "launcher"
        description: "Open/close the launcher (in the island)"
        onPressed: root.mode = root.mode === "launcher" ? "" : "launcher"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "themes"
        description: "Open/close the theme picker (in the island)"
        onPressed: root.mode = root.mode === "themes" ? "" : "themes"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "wallpaper"
        description: "Open/close the wallpaper picker (in the island)"
        onPressed: root.mode = root.mode === "wallpaper" ? "" : "wallpaper"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "clipboard"
        description: "Open/close the clipboard history (in the island)"
        onPressed: root.mode = root.mode === "clipboard" ? "" : "clipboard"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "emoji"
        description: "Open/close the emoji picker (in the island)"
        onPressed: root.mode = root.mode === "emoji" ? "" : "emoji"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "music"
        description: "Open/close the music panel (in the island)"
        onPressed: root.mode = root.mode === "music" ? "" : "music"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "perf"
        description: "Open/close the performance page (in the island)"
        onPressed: root.mode = root.mode === "perf" ? "" : "perf"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "binds"
        description: "Open/close the keybind glossary (in the island)"
        onPressed: root.mode = root.mode === "binds" ? "" : "binds"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "control"
        description: "Open/close the control center (in the island)"
        onPressed: root.mode = root.mode === "control" ? "" : "control"
    }
    GlobalShortcut {
        appid: "salchipapa"
        name: "settings"
        description: "Open/close Settings"
        onPressed: root.toggleSettings()
    }

    GlobalShortcut {
        appid: "salchipapa"
        name: "power"
        description: "Open/close the power menu (in the island)"
        onPressed: root.mode = root.mode === "power" ? "" : "power"
    }
}
