pragma Singleton
// Idioma de la shell. La base es el inglés: cada texto visible pasa por I18n.t("English text") y, en
// español, sale su traducción de assets/i18n/es.json (si falta, queda en inglés: nada se rompe).
// Ajustes > System > Language: "auto" (el idioma del sistema, $LANG), "en" o "es". Cambia en vivo:
// las bindings que llaman a t() dependen de `language`, así que se reevalúan solas.
//   I18n.t("Wi-Fi off")                       → "Wi-Fi apagado"
//   I18n.t("{n} notifications", { n: 3 })     → "3 notificaciones"
//   I18n.date(new Date(), "dddd • d MMM")     → "lunes • 1 dic" (nombres de días y meses traducidos)
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string systemLanguage: (Quickshell.env("LANG") || Quickshell.env("LC_ALL") || "").startsWith("es") ? "es" : "en"
    readonly property string language: {
        const l = Config.opt.language;
        return l === "en" || l === "es" ? l : systemLanguage;
    }
    readonly property var locale: Qt.locale(language === "es" ? "es_ES" : "en_US")
    property var es: ({})

    function t(text: string, args: var): string {
        let s = text;
        if (language === "es") {
            const tr = es[text];
            if (tr !== undefined && tr !== "")
                s = tr;
        }
        if (args)
            for (const k in args)
                s = s.split("{" + k + "}").join(String(args[k]));
        return s;
    }

    function date(d: var, format: string): string {
        return d.toLocaleString(locale, format);
    }

    FileView {
        path: Qt.resolvedUrl("../assets/i18n/es.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.es = JSON.parse(text());
            } catch (e) {
                console.warn("I18n: es.json no es JSON válido:", e);
            }
        }
    }
}
