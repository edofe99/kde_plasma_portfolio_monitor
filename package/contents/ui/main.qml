pragma ComponentBehavior: Bound
import QtQuick
import org.kde.plasma.components as PC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    property bool hidden: false
    property bool busy: false
    property bool refreshPending: false
    property var portfolios: []
    property string error: ""
    property string updated: ""
    property string runningDefinitions: ""
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Portfolio Monitor"
    toolTipSubText: error || "Left-click: positions · Middle-click: toggle amounts"

    function escapeHtml(text) {
        return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }
    function money(value, signed) {
        return (signed && value >= 0 ? "+" : "") + value.toLocaleString(Qt.locale("en_US"), "f", 0) + "€"
    }
    function percent(value) { return (value >= 0 ? "+" : "") + (value * 100).toFixed(2) + "%" }
    function colored(value, text) {
        const color = value >= 0 ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
        return '<font color="' + color + '">' + text + '</font>'
    }
    function summary(p) {
        return escapeHtml(p.name) + ": " + (hidden ? "" : money(p.value, false) + " ")
            + "(" + colored(p.day_gain, percent(p.day_gain)) + " | "
            + (hidden ? colored(p.gain, percent(p.gain)) : colored(p.day_profit, money(p.day_profit, true))) + ")"
    }
    function shellQuote(text) { return "'" + String(text).replace(/'/g, "'\\''") + "'" }
    function refresh() {
        if (busy) { refreshPending = true; return }
        busy = true
        runningDefinitions = root.plasmoid.configuration.portfolios
        const script = decodeURIComponent(Qt.resolvedUrl("../code/ptf_monitor.py").toString().replace(/^file:\/\//, ""))
        let command = "timeout 90s " + shellQuote(root.plasmoid.configuration.uvPath)
            + " run --with yfinance " + shellQuote(script) + " --json"
        if (runningDefinitions)
            command += " --portfolios " + shellQuote(runningDefinitions)
        runner.connectSource(command)
    }
    function configure() { root.plasmoid.internalAction("configure").trigger() }

    Plasma5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
            // An edit during a download makes that response obsolete.
            if (root.runningDefinitions === root.plasmoid.configuration.portfolios) {
                try {
                    const result = JSON.parse(data.stdout)
                    if (!root.plasmoid.configuration.portfolios && result.definitions) {
                        root.plasmoid.configuration.portfolios = JSON.stringify(result.definitions)
                        // This response already contains the initial holdings.
                        root.refreshPending = false
                    }
                    if (result.error) throw new Error(result.error)
                    root.portfolios = result.portfolios
                    root.updated = new Date(result.updated).toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
                    root.error = ""
                } catch (e) {
                    root.error = data["exit code"] === 124 ? "Quote request timed out. Try Refresh."
                        : (data.stdout.trim() ? String(e) : (data.stderr.trim() || "Could not run uv. Check its path in settings."))
                }
            }
            root.busy = false
            if (root.refreshPending) { root.refreshPending = false; root.refresh() }
        }
    }
    Connections {
        target: root.plasmoid.configuration
        function onPortfoliosChanged() {
            root.portfolios = []
            root.updated = ""
            root.refresh()
        }
        function onUvPathChanged() { root.refresh() }
    }
    Timer {
        interval: Math.max(1, root.plasmoid.configuration.refreshMinutes) * 60000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }
    Component.onCompleted: refresh()

    compactRepresentation: Item {
        implicitWidth: panelText.implicitWidth + 16
        implicitHeight: panelText.implicitHeight + 8
        Layout.minimumWidth: implicitWidth
        PC.Label {
            id: panelText
            anchors.centerIn: parent
            textFormat: Text.RichText
            text: (root.error ? "⚠ " : "") + (root.portfolios.length
                ? root.portfolios.map(p => root.summary(p)).join(" &nbsp; ")
                : root.busy ? "Loading portfolios…" : root.error ? "Portfolio error" : "Add portfolios…")
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onClicked: function(mouse) {
                if (mouse.button === Qt.MiddleButton) root.hidden = !root.hidden
                else root.expanded = !root.expanded
            }
        }
    }

    fullRepresentation: PortfolioView { monitor: root }
}
