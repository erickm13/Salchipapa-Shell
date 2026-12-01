pragma Singleton
// Configuración global de la shell, PERSISTENTE en ~/.config/salchipapa-shell/config.json.
// La edita el panel de ajustes (Settings.qml) vía `Config.opt.<clave> = valor` y se guarda
// sola (onAdapterUpdated -> writeAdapter). El resto de la shell lee los accesos readonly.
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Diseño de barra activo (no persistido por ahora)
    property string design: "island"
    // Estado temporal del modo de juego; nunca se guarda en config.json.
    property bool gameMode: false

    // Objeto de ajustes para EDITAR desde el panel (p.ej. Config.opt.barHeight = 40)
    property alias opt: settings

    // --- Accesos READONLY para el resto de la shell ---
    readonly property int workspaceCount: settings.workspaceCount
    readonly property int topMargin: settings.gapFromEdge // separación de la barra al borde superior
    // Bar & Island
    readonly property bool notchMode: settings.notchMode
    readonly property bool islandAllScreens: settings.islandAllScreens
    readonly property bool islandFollowFocus: settings.islandFollowFocus
    readonly property string primaryMonitor: settings.primaryMonitor
    readonly property bool islandCloseOnClickOutside: settings.islandCloseOnClickOutside
    readonly property int barHeight: settings.barHeight
    readonly property int collapsedWidth: settings.collapsedWidth
    readonly property int expandedHeight: settings.expandedHeight
    readonly property int innerPadding: settings.innerPadding
    // Media
    readonly property int mediaTitleWidth: settings.mediaTitleWidth
    readonly property int mediaAlbumArtSize: settings.mediaAlbumArtSize
    readonly property bool mediaShowAlbum: settings.mediaShowAlbum
    readonly property bool mediaShowArtist: settings.mediaShowArtist
    readonly property bool mediaShowControls: settings.mediaShowControls
    readonly property bool mediaShowLyrics: settings.mediaShowLyrics
    readonly property bool mediaScrollToChangeTrack: settings.mediaScrollToChangeTrack
    // Clock & Date
    readonly property bool clock24Hour: settings.clock24Hour
    readonly property bool clockShowSeconds: settings.clockShowSeconds
    readonly property bool clockShowWorkspaceDots: settings.clockShowWorkspaceDots
    readonly property bool clockShowBatteryWifi: settings.clockShowBatteryWifi
    readonly property bool clockShowBatteryPercent: settings.clockShowBatteryPercent
    readonly property bool clockShowNowPlaying: settings.clockShowNowPlaying
    readonly property bool mascotEnabled: settings.mascotEnabled
    readonly property string mascotSprite: settings.mascotSprite
    readonly property int mascotRandomMinutes: settings.mascotRandomMinutes
    readonly property bool clockShowDownloads: settings.clockShowDownloads
    readonly property bool clockShowBluetooth: settings.clockShowBluetooth
    readonly property bool clockShowUnreadNotifs: settings.clockShowUnreadNotifs
    readonly property bool clockExpandedWorkspaces: settings.clockExpandedWorkspaces
    readonly property bool clockExpandedStatus: settings.clockExpandedStatus
    readonly property bool clockExpandedMedia: settings.clockExpandedMedia
    readonly property int clockWeekStart: settings.clockWeekStart
    readonly property int clockCalendarDayHeight: settings.clockCalendarDayHeight
    readonly property bool clockShowNeighbouringMonths: settings.clockShowNeighbouringMonths
    // Appearance
    readonly property string appearanceAccent: settings.appearanceAccent
    readonly property bool appearanceColorBurst: settings.appearanceColorBurst
    readonly property int appearanceFontSize: settings.appearanceFontSize
    readonly property string appearanceBodyFont: settings.appearanceBodyFont
    readonly property string appearanceDisplayFont: settings.appearanceDisplayFont
    readonly property int appearanceSpacingUnit: settings.appearanceSpacingUnit
    readonly property int appearanceSmallRadius: settings.appearanceSmallRadius
    readonly property int appearanceMediumRadius: settings.appearanceMediumRadius
    readonly property int appearanceLargeRadius: settings.appearanceLargeRadius
    readonly property bool appearanceScreenCorners: settings.appearanceScreenCorners
    readonly property int appearanceScreenCornerRadius: settings.appearanceScreenCornerRadius
    readonly property int appearanceIconSize: settings.appearanceIconSize
    readonly property int appearanceIconStroke: settings.appearanceIconStroke
    readonly property int appearanceSurfaceLift: settings.appearanceSurfaceLift
    readonly property int appearanceDividerStrength: settings.appearanceDividerStrength
    readonly property int appearanceSecondaryText: settings.appearanceSecondaryText
    readonly property int appearanceTertiaryText: settings.appearanceTertiaryText
    readonly property int appearanceHoverFill: settings.appearanceHoverFill
    readonly property int appearanceSelectedFill: settings.appearanceSelectedFill
    readonly property int appearanceModalDim: settings.appearanceModalDim
    readonly property int appearanceShadowOpacity: settings.appearanceShadowOpacity
    readonly property int appearanceShadowBlur: settings.appearanceShadowBlur
    readonly property int appearanceShadowOffset: settings.appearanceShadowOffset
    readonly property int appearanceShadowSpread: settings.appearanceShadowSpread
    readonly property int appearanceWallpaperCrossfade: Math.max(500, Math.min(3000, settings.appearanceWallpaperCrossfade))
    // Motion
    readonly property bool motionReduce: settings.motionReduce
    readonly property int motionMovementDuration: motionReduce ? 0 : settings.motionMovementDuration
    readonly property int motionFadeDuration: motionReduce ? 0 : settings.motionFadeDuration
    readonly property int motionHoverDuration: motionReduce ? 0 : settings.motionHoverDuration
    readonly property int motionBounce: motionReduce ? 0 : settings.motionBounce
    // Launcher
    readonly property int launcherWidth: settings.launcherWidth
    readonly property int launcherRowHeight: settings.launcherRowHeight
    readonly property int launcherRowsBeforeScrolling: settings.launcherRowsBeforeScrolling
    // Notifications / OSD
    readonly property int notificationPopupTimeout: settings.notificationPopupTimeout
    readonly property int notificationUrgentTimeout: settings.notificationUrgentTimeout
    readonly property int notificationWidth: settings.notificationWidth
    readonly property int notificationMaxVisible: Math.max(1, Math.min(3, settings.notificationMaxVisible))
    readonly property bool notificationQueueHidden: settings.notificationQueueHidden
    readonly property bool notificationTimeoutBar: settings.notificationTimeoutBar
    readonly property int notificationProgressWait: settings.notificationProgressWait
    readonly property bool notificationDownloads: settings.notificationDownloads
    readonly property bool notificationBatteryLow: settings.notificationBatteryLow
    readonly property int notificationBatteryLowPercent: settings.notificationBatteryLowPercent
    readonly property int notificationBatteryCriticalPercent: settings.notificationBatteryCriticalPercent
    readonly property bool notificationShowBody: settings.notificationShowBody
    readonly property bool notificationSound: settings.notificationSound
    readonly property int notificationHistoryHeight: settings.notificationHistoryHeight
    readonly property int osdOnScreenTime: settings.osdOnScreenTime
    readonly property int osdLevelBarThickness: settings.osdLevelBarThickness
    // Control Center
    readonly property int controlCenterSlots: settings.controlCenterSlots
    readonly property string controlCenterLayout: settings.controlCenterLayout
    // Lock Screen
    readonly property bool lockShowDate: settings.lockShowDate
    readonly property bool lockShowClock: settings.lockShowClock
    readonly property bool lockClock24Hour: settings.lockClock24Hour
    readonly property bool lockShowMusic: settings.lockShowMusic
    readonly property bool lockPlayerArtBackground: settings.lockPlayerArtBackground
    readonly property bool lockShowStatus: settings.lockShowStatus
    readonly property bool lockShowNotifications: settings.lockShowNotifications
    readonly property bool lockShowMascot: settings.lockShowMascot
    readonly property bool lockShowSystemCards: settings.lockShowSystemCards
    readonly property bool lockNotificationContent: settings.lockNotificationContent
    readonly property int lockBackgroundBlur: settings.lockBackgroundBlur
    readonly property int lockBackgroundDim: settings.lockBackgroundDim
    readonly property int lockAvatarSize: settings.lockAvatarSize
    readonly property int lockAvatarWaves: settings.lockAvatarWaves
    readonly property int lockAvatarWaveDepth: settings.lockAvatarWaveDepth
    readonly property real lockAvatarZoom: settings.lockAvatarZoom
    readonly property real lockAvatarCropX: settings.lockAvatarCropX
    readonly property real lockAvatarCropY: settings.lockAvatarCropY
    readonly property bool lockAvatarSpin: settings.lockAvatarSpin
    readonly property int lockAvatarSpinSeconds: settings.lockAvatarSpinSeconds
    readonly property int lockAvatarBreathe: settings.lockAvatarBreathe
    readonly property bool idleLockEnabled: settings.idleLockEnabled
    readonly property int idleLockMinutes: settings.idleLockMinutes
    readonly property bool idleSuspendEnabled: settings.idleSuspendEnabled
    readonly property int idleSuspendMinutes: settings.idleSuspendMinutes
    readonly property bool idleBatteryLockEnabled: settings.idleBatteryLockEnabled
    readonly property int idleBatteryLockMinutes: settings.idleBatteryLockMinutes
    readonly property bool idleBatterySuspendEnabled: settings.idleBatterySuspendEnabled
    readonly property int idleBatterySuspendMinutes: settings.idleBatterySuspendMinutes
    // Hyprland window blur
    readonly property bool windowBlurEnabled: settings.windowBlurEnabled
    readonly property bool touchpadEnabled: settings.touchpadEnabled
    // Glosario de atajos (Super+/): pestañas por app; Ajustes > Shortcuts elige cuáles se ven
    readonly property var keybindApps: [
        { id: "hyprland", label: "Hyprland", icon: "keyboard", sub: "lua/keybinds.lua" },
        { id: "vscode", label: "VS Code", icon: "code", sub: "keybindings.json, extensions, defaults and Vim" },
        { id: "nvim", label: "Neovim", icon: "edit_note", sub: "Your config, LazyVim and plugins" },
        { id: "terminal", label: "Terminal", icon: "terminal", sub: "keys (fish): commands, abbreviations, fzf, git, lazygit" },
        { id: "herdr", label: "herdr", icon: "smart_toy", sub: "config.toml (keys + commands) + defaults" },
        { id: "foot", label: "foot", icon: "terminal", sub: "Defaults + ~/.config/foot/foot.ini" },
        { id: "zellij", label: "zellij", icon: "grid_view", sub: "~/.config/zellij/config.kdl" },
        { id: "ghostty", label: "Ghostty", icon: "web_asset", sub: "ghostty +list-keybinds" },
        { id: "yazi", label: "yazi", icon: "folder", sub: "Defaults (+ keymap.toml)" },
        { id: "firefox", label: "Firefox", icon: "public", sub: "Most useful defaults + Surfingkeys (from the installed extension)" },
        { id: "obsidian", label: "Obsidian", icon: "diamond", sub: "Defaults + hotkeys.json" }
    ]
    readonly property var keybindHidden: settings.keybindHiddenTabs.split(",").filter(x => x !== "")
    readonly property var keybindTabs: {
        const v = keybindApps.filter(a => !keybindHidden.includes(a.id));
        return v.length > 0 ? v : [keybindApps[0]];
    }
    readonly property string appearanceMatugenType: settings.appearanceMatugenType
    readonly property int appearanceMatugenIntensity: settings.appearanceMatugenIntensity
    readonly property bool recordSound: settings.recordSound
    readonly property int windowBlurSize: settings.windowBlurSize
    readonly property int windowBlurPasses: settings.windowBlurPasses

    FileView {
        path: Quickshell.env("HOME") + "/.config/salchipapa-shell/config.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter(); // crea el archivo con los valores por defecto
        }

        JsonAdapter {
            id: settings

            // General
            property int workspaceCount: 5
            property string language: "auto" // "auto" (el de $LANG), "en" o "es" (common/I18n.qml)

            // Bar & Island
            property bool notchMode: false
            property bool islandAllScreens: true // false = solo en el monitor principal (Overlay.primaryMonitor)
            property bool islandFollowFocus: false // sin islandAllScreens: la isla va al monitor enfocado
            property string primaryMonitor: "" // conector elegido en Display > Primary monitor
            property bool islandCloseOnClickOutside: true // clic fuera de la isla = cerrar el modo abierto
            property int barHeight: 30
            property int collapsedWidth: 90
            property int expandedHeight: 190
            property int gapFromEdge: 6
            property int innerPadding: 18

            // Media
            property int mediaTitleWidth: 104
            property int mediaAlbumArtSize: 90
            property bool mediaShowAlbum: true
            property bool mediaShowArtist: true
            property bool mediaShowControls: true
            property bool mediaShowLyrics: false
            property bool mediaScrollToChangeTrack: true

            // Clock & Date
            property bool clock24Hour: true
            property bool clockShowSeconds: false
            property bool clockShowWorkspaceDots: true
            property bool clockShowBatteryWifi: true
            property bool clockShowBatteryPercent: true
            property bool clockShowUnreadNotifs: true // campana + número de notificaciones sin descartar
            property bool clockShowBluetooth: true // icono de Bluetooth (gris apagado, verde encendido)
            property bool clockShowDownloads: true // flecha de descarga en la isla mientras baja algo
            property bool mascotEnabled: false // mascota que pasea por el hueco vacío de la isla
            // Hoja de sprites propia (ruta a un PNG con fotogramas cuadrados en fila, mirando a la
            // derecha); vacío = la salchipapa de assets/mascot. Ajustes lista las que haya en
            // ~/.config/salchipapa-shell/mascots
            property string mascotSprite: "" // "random" = va cambiando sola
            property int mascotRandomMinutes: 5 // cada cuánto cambia con "random"
            property bool clockShowNowPlaying: true // barritas animadas en la isla mientras suena música
            property bool clockExpandedWorkspaces: true
            property bool clockExpandedStatus: true
            property bool clockExpandedMedia: true
            property int clockWeekStart: 0 // 0 = domingo, 6 = sábado
            property int clockCalendarDayHeight: 32
            property bool clockShowNeighbouringMonths: true

            // Appearance
            property string appearanceAccent: "" // vacío = color principal del tema
            property bool appearanceColorBurst: false
            property int appearanceFontSize: 15
            property string appearanceBodyFont: "" // vacío = fuente predeterminada de Qt
            property string appearanceDisplayFont: ""
            property int appearanceSpacingUnit: 4
            property int appearanceSmallRadius: 10
            property int appearanceMediumRadius: 14
            property int appearanceLargeRadius: 18
            property bool appearanceScreenCorners: true
            property int appearanceScreenCornerRadius: 14
            property int appearanceIconSize: 18
            property int appearanceIconStroke: 10
            property int appearanceSurfaceLift: 2
            property int appearanceDividerStrength: 15
            property int appearanceSecondaryText: 55
            property int appearanceTertiaryText: 50
            property int appearanceHoverFill: 8
            property int appearanceSelectedFill: 13
            property int appearanceModalDim: 50
            property int appearanceShadowOpacity: 63
            property int appearanceShadowBlur: 100
            property int appearanceShadowOffset: 8
            property int appearanceShadowSpread: 74
            property int appearanceWallpaperCrossfade: 500

            // Motion
            property bool motionReduce: false
            property int motionMovementDuration: 420
            property int motionFadeDuration: 180
            property int motionHoverDuration: 150
            property int motionBounce: 40

            // Launcher
            property int launcherWidth: 600
            property int launcherRowHeight: 50
            property int launcherRowsBeforeScrolling: 6

            // Notifications / OSD
            property int notificationPopupTimeout: 4000
            property int notificationUrgentTimeout: 8000
            property int notificationWidth: 580
            property int notificationMaxVisible: 3 // a la vez en la isla (1-3); el resto va al "+N"
            property bool notificationQueueHidden: true // las del "+N" también suben al irse las de arriba
            property bool notificationTimeoutBar: true
            property int notificationProgressWait: 30 // s que espera a una descarga en curso (0 = nada)
            property bool notificationDownloads: true // aviso al terminar una descarga
            property bool notificationBatteryLow: true // aviso de batería baja (services/Battery.qml)
            property int notificationBatteryLowPercent: 20
            property int notificationBatteryCriticalPercent: 10 // este no se va solo
            property bool notificationShowBody: true
            property bool notificationSound: true
            property int notificationHistoryHeight: 200
            property int osdOnScreenTime: 1500
            property int osdLevelBarThickness: 6

            // Control Center
            property int controlCenterSlots: 8
            property string controlCenterLayout: ""

            // Lock Screen
            property bool lockShowDate: true
            property bool lockShowClock: true
            property bool lockClock24Hour: false
            property bool lockShowMusic: true
            property bool lockPlayerArtBackground: true // carátula de fondo del reproductor (false = en un cuadro)
            property bool lockShowStatus: true // wifi, Bluetooth, mute y batería arriba a la derecha
            property bool lockShowNotifications: true
            property bool lockShowMascot: true // la mascota de la isla, si está activada
            property bool lockShowSystemCards: true // columnas laterales (sistema, música, uso, notificaciones)
            property bool lockNotificationContent: true // false = solo qué app avisó, sin el texto
            property int lockBackgroundBlur: 100
            property int lockBackgroundDim: 40
            // Foto de perfil (~/.face) en la pantalla de bloqueo
            property int lockAvatarSize: 220
            property int lockAvatarWaves: 9 // 0 = círculo
            property int lockAvatarWaveDepth: 10 // % del radio
            // Encuadre (editor de Lock Screen): zoom 1..4 y punto de la foto (0..1) en el centro
            property real lockAvatarZoom: 1
            property real lockAvatarCropX: 0.5
            property real lockAvatarCropY: 1 // por defecto, abajo
            property bool lockAvatarSpin: true
            property int lockAvatarSpinSeconds: 24 // segundos por vuelta
            property int lockAvatarBreathe: 10 // % que crece al respirar (0 = sin respirar)
            property bool idleLockEnabled: true
            property int idleLockMinutes: 5
            property bool idleSuspendEnabled: true
            property int idleSuspendMinutes: 15
            // Lo mismo con la batería (desenchufado); los idle* de arriba son para enchufado.
            property bool idleBatteryLockEnabled: true
            property int idleBatteryLockMinutes: 3
            property bool idleBatterySuspendEnabled: true
            property int idleBatterySuspendMinutes: 10

            // Hyprland window blur
            property bool windowBlurEnabled: true
            property bool touchpadEnabled: true
            property string keybindHiddenTabs: "" // ids separados por comas (las apps nuevas salen visibles)
            // Colores desde el fondo (scripts/wallpaper.sh): estilo de matugen e intensidad 0 pastel, 1 media, 2 viva
            property string appearanceMatugenType: "scheme-tonal-spot"
            property int appearanceMatugenIntensity: 0
            property bool recordSound: true // grabación de pantalla con sonido (card del centro de control)
            property int windowBlurSize: 5
            property int windowBlurPasses: 2
        }
    }
}
